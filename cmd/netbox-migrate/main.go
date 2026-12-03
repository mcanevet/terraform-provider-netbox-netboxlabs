// Command netbox-migrate rewrites a Terraform configuration written for the
// community NetBox provider, e-breuninger/netbox 5.x or 6.0, for
// netboxlabs/netbox.
//
//	netbox-migrate [-check] [-from 5|6] [DIR]
//
// It rewrites every .tf file under DIR, writes moved blocks for the resources
// this provider names differently, lists what it could not translate, and
// prints the commands that move the state across. See
// docs/guides/migrating-from-e-breuninger.md.
package main

import (
	"flag"
	"fmt"
	"io"
	"io/fs"
	"maps"
	"os"
	"path/filepath"
	"slices"
	"strings"

	"github.com/netboxlabs/terraform-provider-netbox/internal/migrate"
)

func main() { os.Exit(run(os.Args[1:], os.Stdout, os.Stderr)) }

func run(args []string, stdout, stderr io.Writer) int {
	flags := flag.NewFlagSet("netbox-migrate", flag.ContinueOnError)
	flags.SetOutput(stderr)
	check := flags.Bool("check", false, "report what would change, and change nothing")
	from := flags.Int("from", 0, "the e-breuninger/netbox major version the configuration is written for, 5 or 6; read from its version constraint when unset")
	flags.Usage = func() {
		fmt.Fprintln(stderr, "usage: netbox-migrate [-check] [-from 5|6] [DIR]")
		fmt.Fprintln(stderr, "Rewrites the Terraform configuration under DIR (default .) from e-breuninger/netbox to netboxlabs/netbox.")
		flags.PrintDefaults()
	}
	if err := flags.Parse(args); err != nil {
		return 2
	}
	root := "."
	if flags.NArg() > 0 {
		root = flags.Arg(0)
	}

	modules, err := readModules(root)
	if err != nil {
		fmt.Fprintln(stderr, err)
		return 1
	}
	major := *from
	if major == 0 {
		all := map[string][]byte{}
		for _, files := range modules {
			maps.Copy(all, files)
		}
		var where string
		if major, where = migrate.DetectMajor(all); major == 0 {
			major = 5
			fmt.Fprintln(stdout, "No version constraint for e-breuninger/netbox found; rewriting as 5.x. Give -from 6 for a 6.0 configuration.")
		} else {
			fmt.Fprintf(stdout, "Rewriting as e-breuninger/netbox %d.x, from the version constraint in %s.\n", major, where)
		}
	}
	m, err := migrate.MappingFor(major)
	if err != nil {
		fmt.Fprintln(stderr, err)
		return 1
	}
	ours, err := migrate.Ours()
	if err != nil {
		fmt.Fprintln(stderr, err)
		return 1
	}
	rw := migrate.NewRewriter(m, ours)

	var notes []migrate.Note
	removals := map[string][]string{}
	written, moves := 0, 0
	for _, dir := range slices.Sorted(maps.Keys(modules)) {
		res, err := rw.Module(dir, modules[dir])
		if err != nil {
			fmt.Fprintln(stderr, err)
			return 1
		}
		notes = append(notes, res.Notes...)
		if len(res.Removals) > 0 {
			removals[dir] = res.Removals
		}
		moves += res.Moves
		for _, path := range slices.Sorted(maps.Keys(res.Files)) {
			written++
			if *check {
				fmt.Fprintf(stdout, "would rewrite %s\n", path)
				continue
			}
			if err := os.WriteFile(path, res.Files[path], 0o644); err != nil {
				fmt.Fprintln(stderr, err)
				return 1
			}
			fmt.Fprintf(stdout, "rewrote %s\n", path)
		}
	}

	verb := "Rewrote"
	if *check {
		verb = "Would rewrite"
	}
	fmt.Fprintf(stdout, "\n%s %d file(s) in %d module(s), with %d moved block(s).\n", verb, written, len(modules), moves)
	if len(notes) > 0 {
		fmt.Fprintf(stdout, "\nTo finish by hand (%d):\n", len(notes))
		for _, n := range notes {
			fmt.Fprintf(stdout, "  %s\n", n)
		}
	}
	fmt.Fprintln(stdout, "\nThen, in each root module, with the state of every workspace.")
	fmt.Fprintln(stdout, "Terraform records the provider under registry.terraform.io:")
	fmt.Fprintln(stdout, "  terraform state replace-provider registry.terraform.io/e-breuninger/netbox registry.terraform.io/netboxlabs/netbox")
	fmt.Fprintln(stdout, "OpenTofu records it under registry.opentofu.org, so the same state needs:")
	fmt.Fprintln(stdout, "  tofu state replace-provider registry.opentofu.org/e-breuninger/netbox registry.opentofu.org/netboxlabs/netbox")
	for _, dir := range slices.Sorted(maps.Keys(removals)) {
		for _, addr := range removals[dir] {
			fmt.Fprintf(stdout, "  terraform state rm '%s'    # declared in %s; with OpenTofu, tofu state rm. Prefix it with its module address if it is in a module\n", addr, dir)
		}
	}
	fmt.Fprintln(stdout, "  terraform init -upgrade    # tofu init -upgrade, for OpenTofu")
	fmt.Fprintln(stdout, "  terraform plan    # expect no changes beyond what is listed above")
	return 0
}

// readModules reads the .tf files under root, grouped by directory, leaving
// out .terraform and other hidden directories.
func readModules(root string) (map[string]map[string][]byte, error) {
	modules := map[string]map[string][]byte{}
	err := filepath.WalkDir(root, func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() {
			if path != root && strings.HasPrefix(d.Name(), ".") {
				return filepath.SkipDir
			}
			return nil
		}
		if !strings.HasSuffix(path, ".tf") || filepath.Base(path) == migrate.MovedFile {
			return nil
		}
		src, err := os.ReadFile(path)
		if err != nil {
			return err
		}
		dir := filepath.Dir(path)
		if modules[dir] == nil {
			modules[dir] = map[string][]byte{}
		}
		modules[dir][path] = src
		return nil
	})
	if err == nil && len(modules) == 0 {
		err = fmt.Errorf("no .tf files under %s", root)
	}
	return modules, err
}
