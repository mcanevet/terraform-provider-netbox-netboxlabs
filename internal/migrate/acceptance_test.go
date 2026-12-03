package migrate

import (
	"bytes"
	"crypto/rand"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"testing"
)

// corpora are the community configurations the test migrates, each run on
// the NetBox versions its release works with: 5.8.0 supports NetBox up to
// 4.6.5 and works on 4.7, and 6.0 supports 4.6.8 to 4.6.10. leaveOut names
// the files a release cannot apply on a version.
var corpora = []struct {
	dir      string
	on       func(netbox []int) bool
	leaveOut func(netbox []int) []string
}{
	{"corpus", func(v []int) bool { return (v[1] == 6 && v[2] <= 5) || v[1] == 7 }, func(v []int) []string {
		if v[1] == 6 {
			// 5.8.0 sends a token's plaintext again right after creating
			// it, which NetBox 4.6 refuses for an existing token.
			return []string{"tokens.tf"}
		}
		return nil
	}},
	{"corpus-6", func(v []int) bool { return v[1] == 6 && v[2] >= 8 }, func([]int) []string { return nil }},
}

// TestAccMigrateFromEBreuninger migrates real state the way the guide says
// to: apply a corpus with the community provider, run
// `terraform state replace-provider` and netbox-migrate, then require this
// provider to plan no changes, and to stay that way after an apply. Needs
// TF_ACC, the acceptance tests' NetBox in NETBOX_SERVER_URL and
// NETBOX_API_TOKEN with its version in NETBOX_VERSION, Terraform, and the
// Terraform Registry.
func TestAccMigrateFromEBreuninger(t *testing.T) {
	if os.Getenv("TF_ACC") == "" {
		t.Skip("set TF_ACC to run acceptance tests")
	}
	if _, err := exec.LookPath("terraform"); err != nil {
		t.Skip("terraform is not on PATH")
	}
	var netbox []int
	for _, p := range strings.SplitN(os.Getenv("NETBOX_VERSION"), ".", 3) {
		n, err := strconv.Atoi(p)
		if err != nil {
			t.Skip("set NETBOX_VERSION, as testing/.env does, to choose the corpora")
		}
		netbox = append(netbox, n)
	}
	if len(netbox) != 3 {
		t.Skip("set NETBOX_VERSION, as testing/.env does, to choose the corpora")
	}
	for _, c := range corpora {
		t.Run(c.dir, func(t *testing.T) {
			if !c.on(netbox) {
				t.Skipf("the community release in %s does not support NetBox %s", c.dir, os.Getenv("NETBOX_VERSION"))
			}
			migrateCorpus(t, c.dir, c.leaveOut(netbox))
		})
	}
}

func migrateCorpus(t *testing.T, corpusDir string, leaveOut []string) {
	bin := t.TempDir()
	build := exec.Command("go", "build", "-o", filepath.Join(bin, "terraform-provider-netbox"), "../..")
	if out, err := build.CombinedOutput(); err != nil {
		t.Fatalf("building the provider: %v\n%s", err, out)
	}
	tfrc := filepath.Join(t.TempDir(), "dev.tfrc")
	overrides := fmt.Sprintf("provider_installation {\n  dev_overrides {\n    %q = %q\n  }\n  direct {}\n}\n", targetProvider, bin)
	if err := os.WriteFile(tfrc, []byte(overrides), 0o644); err != nil {
		t.Fatal(err)
	}

	dir, pfx := t.TempDir(), []byte(prefix())
	sources, _ := filepath.Glob(filepath.Join("testdata", corpusDir, "*.tf"))
	for _, src := range sources {
		if slices.Contains(leaveOut, filepath.Base(src)) {
			continue
		}
		corpus, err := os.ReadFile(src)
		if err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(filepath.Join(dir, filepath.Base(src)), bytes.ReplaceAll(corpus, []byte("PFX"), pfx), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	tf := func(args ...string) (string, error) {
		cmd := exec.Command("terraform", args...)
		cmd.Dir = dir
		cmd.Env = append(os.Environ(), "TF_CLI_CONFIG_FILE="+tfrc, "TF_IN_AUTOMATION=1", "CHECKPOINT_DISABLE=1")
		out, err := cmd.CombinedOutput()
		return string(out), err
	}
	must := func(args ...string) string {
		t.Helper()
		out, err := tf(args...)
		if err != nil {
			t.Fatalf("terraform %s: %v\n%s", strings.Join(args, " "), err, out)
		}
		return out
	}

	must("init", "-input=false", "-no-color")
	t.Cleanup(func() {
		if out, err := tf("destroy", "-auto-approve", "-input=false", "-no-color"); err != nil {
			t.Logf("cleaning up: %v\n%s", err, out)
		}
	})
	// NetBox now and then answers concurrent writes to a device and its
	// interfaces with a Postgres deadlock, which the community provider does
	// not retry, so it applies one resource at a time.
	must("apply", "-auto-approve", "-input=false", "-no-color", "-parallelism=1")

	must("state", "replace-provider", "-auto-approve", "registry.terraform.io/"+sourceProvider, "registry.terraform.io/"+targetProvider)
	ours, err := Ours()
	if err != nil {
		t.Fatal(err)
	}
	files := map[string][]byte{}
	paths, _ := filepath.Glob(filepath.Join(dir, "*.tf"))
	for _, p := range paths {
		files[p], _ = os.ReadFile(p)
	}
	major, _ := DetectMajor(files)
	m, err := MappingFor(major)
	if err != nil {
		t.Fatal(err)
	}
	res, err := NewRewriter(m, ours).Module(dir, files)
	if err != nil {
		t.Fatal(err)
	}
	for path, content := range res.Files {
		if err := os.WriteFile(path, content, 0o644); err != nil {
			t.Fatal(err)
		}
	}
	for _, n := range res.Notes {
		t.Logf("note: %s", n)
	}
	for _, addr := range res.Removals {
		must("state", "rm", addr)
	}
	// The guide's `terraform init -upgrade` comes next; here the development
	// override stands in for the Registry, so there is nothing to install.

	// Outputs may change type, an ID read through a data source becoming a
	// number, so only changes to resources count; and an update that leaves
	// every value as it is only changes which values are marked sensitive,
	// as netbox_token's key, which the community provider marks.
	for _, step := range []string{"after migrating", "after applying"} {
		out := must("plan", "-out=migrated.plan", "-input=false", "-no-color")
		var plan struct {
			ResourceChanges []struct {
				Address string `json:"address"`
				Change  struct {
					Actions []string        `json:"actions"`
					Before  json.RawMessage `json:"before"`
					After   json.RawMessage `json:"after"`
				} `json:"change"`
			} `json:"resource_changes"`
		}
		if err := json.Unmarshal([]byte(must("show", "-json", "migrated.plan")), &plan); err != nil {
			t.Fatal(err)
		}
		var changed []string
		for _, rc := range plan.ResourceChanges {
			a := rc.Change.Actions
			switch {
			case len(a) == 1 && a[0] == "no-op":
			case len(a) == 1 && a[0] == "update" && bytes.Equal(rc.Change.Before, rc.Change.After):
				t.Logf("%s, %s changes only which values are marked sensitive", step, rc.Address)
			default:
				changed = append(changed, fmt.Sprintf("%s %v", rc.Address, a))
			}
		}
		if len(changed) > 0 {
			t.Fatalf("%s, the plan changes %d resource(s): %s\n%s", step, len(changed), strings.Join(changed, ", "), out)
		}
		if step == "after migrating" {
			must("apply", "-auto-approve", "-input=false", "-no-color")
		}
	}
}

func prefix() string {
	b := make([]byte, 5)
	_, _ = rand.Read(b)
	return fmt.Sprintf("mig%x", b)
}
