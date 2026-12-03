package migrate

import (
	"encoding/json"
	"flag"
	"maps"
	"os"
	"path/filepath"
	"slices"
	"sort"
	"strings"
	"testing"

	"github.com/netboxlabs/terraform-provider-netbox/internal/provider"
)

var update = flag.Bool("update", false, "rewrite the golden files")

type snapshotBlock struct {
	Attributes map[string]struct {
		Type         string `json:"type"`
		Configurable bool   `json:"configurable"`
	} `json:"attributes"`
	Blocks map[string]*snapshotBlock `json:"blocks"`
}

type snapshot struct {
	Version         string                    `json:"version"`
	ProviderOptions []string                  `json:"provider_options"`
	Resources       map[string]*snapshotBlock `json:"resources"`
	DataSources     map[string]*snapshotBlock `json:"data_sources"`
}

// load is the 5.x mapping and this provider's schema, for the tests that
// need only one release line.
func load(t *testing.T) (*Mapping, *Schema) {
	t.Helper()
	m, err := EBreuninger()
	if err != nil {
		t.Fatal(err)
	}
	ours, err := Ours()
	if err != nil {
		t.Fatal(err)
	}
	return m, ours
}

// source is one community release line: its mapping, and the snapshot of
// the version the mapping is for.
type source struct {
	m *Mapping
	s *snapshot
}

func sources(t *testing.T) ([]source, *Schema) {
	t.Helper()
	all, err := Mappings()
	if err != nil {
		t.Fatal(err)
	}
	ours, err := Ours()
	if err != nil {
		t.Fatal(err)
	}
	var out []source
	for _, m := range all {
		raw, err := os.ReadFile(filepath.Join("testdata", "e-breuninger-"+m.Version+".json"))
		if err != nil {
			t.Fatal(err)
		}
		var s snapshot
		if err := json.Unmarshal(raw, &s); err != nil {
			t.Fatal(err)
		}
		out = append(out, source{m: m, s: &s})
	}
	return out, ours
}

// eachSource runs a test once per community release line.
func eachSource(t *testing.T, test func(t *testing.T, m *Mapping, ours *Schema, s *snapshot)) {
	all, ours := sources(t)
	for _, src := range all {
		t.Run(src.m.Version, func(t *testing.T) { test(t, src.m, ours, src.s) })
	}
}

// TestEveryResourceAttributeMapped checks every resource and attribute of the
// community provider's schema has a decision: a target this provider has, or
// a stated reason it has none.
func TestEveryResourceAttributeMapped(t *testing.T) {
	eachSource(t, testEveryResourceAttributeMapped)
}

func testEveryResourceAttributeMapped(t *testing.T, m *Mapping, ours *Schema, s *snapshot) {
	rw := NewRewriter(m, ours)
	for _, source := range slices.Sorted(maps.Keys(s.Resources)) {
		block := s.Resources[source]
		t.Run(source, func(t *testing.T) {
			typ := m.Resources[source]
			variants := map[string]*Type{"": typ}
			switch {
			case typ != nil && typ.Unsupported != "":
				return
			case typ != nil && (typ.By != "" || len(typ.ByParent) > 0):
				variants = typ.Variants
			}
			for key, v := range variants {
				target := v.target(source)
				attrs, ok := ours.Resources[target]
				if !ok {
					t.Fatalf("maps to %s, which this provider does not have", target)
				}
				p := &plan{source: source, target: target, typ: v}
				parent, _, _ := strings.Cut(key, "/")
				for name := range block.Attributes {
					if typ != nil && name == typ.By {
						continue
					}
					if typ != nil && slices.Contains(typ.ByParent, name) && name != parent {
						continue
					}
					r, ok := rw.resolve(p, name, attrs)
					to := attrs[r.Root()]
					switch {
					case !ok:
						t.Errorf("%s has no mapping to %s", name, target)
					case r.Drop != "":
					case to == (Attr{}):
						t.Errorf("%s maps to %s, which %s does not have", name, r.To, target)
					case block.Attributes[name].Configurable && !to.Optional && !to.Required && !to.WriteOnly:
						// A rewritten configuration setting it would fail validation.
						t.Errorf("%s can be set, but maps to %s, which %s only computes", name, r.To, target)
					}
					for k := range r.Set {
						if _, ok := attrs[k]; !ok {
							t.Errorf("%s sets %s, which %s does not have", name, k, target)
						}
					}
				}
				if v != nil {
					for name := range v.Unset {
						if _, ok := attrs[name]; !ok {
							t.Errorf("unset %s: %s has no such attribute", name, target)
						}
					}
				}
				for name := range block.Blocks {
					if v == nil || v.Blocks[name] == "" {
						t.Errorf("block %s has no mapping", name)
					} else if _, ok := attrs[v.Blocks[name]]; !ok {
						t.Errorf("block %s maps to %s, which %s does not have", name, v.Blocks[name], target)
					}
				}
			}
		})
	}
	for source := range m.Resources {
		if _, ok := s.Resources[source]; !ok {
			t.Errorf("the mapping for %s maps %s, which that version does not have", s.Version, source)
		}
	}
}

// TestEveryDataSourceMapped checks each of the community provider's data
// sources becomes one of this provider's, or says why not.
func TestEveryDataSourceMapped(t *testing.T) {
	eachSource(t, testEveryDataSourceMapped)
}

func testEveryDataSourceMapped(t *testing.T, m *Mapping, ours *Schema, s *snapshot) {
	rw := NewRewriter(m, ours)
	for source, block := range s.DataSources {
		typ := m.DataSources[source]
		if typ != nil && typ.Unsupported != "" {
			continue
		}
		target := typ.target(source)
		if _, ok := ours.DataSources[target]; !ok {
			t.Errorf("%s maps to %s, which this provider does not have", source, target)
			continue
		}
		if typ != nil && typ.Results != "" {
			if _, ok := block.Attributes[typ.Results]; !ok {
				t.Errorf("%s has no results attribute %s", source, typ.Results)
			}
			if _, ok := m.Resources[typ.Item]; !ok && typ.Item != "" {
				if _, ok := s.Resources[typ.Item]; !ok {
					t.Errorf("%s: item %s is not a resource", source, typ.Item)
				}
			}
			item := ours.DataSources[rw.singleOf[target]]
			for name, r := range typ.ItemAttributes {
				if _, ok := item[r.Root()]; r.Drop == "" && !ok {
					t.Errorf("%s: item attribute %s maps to %s, which %s does not have", source, name, r.To, rw.singleOf[target])
				}
			}
		}
	}
	for source := range m.DataSources {
		if _, ok := s.DataSources[source]; !ok {
			t.Errorf("the mapping for %s maps data source %s, which that version does not have", s.Version, source)
		}
	}
}

// TestEveryLookupFilters checks every attribute a community single-object
// data source looks objects up by is a filter this provider's list data
// source takes, under its own name or the mapping's, since a lookup this
// provider's data source cannot take becomes a search of the list.
func TestEveryLookupFilters(t *testing.T) {
	eachSource(t, testEveryLookupFilters)
}

func testEveryLookupFilters(t *testing.T, m *Mapping, ours *Schema, s *snapshot) {
	for _, source := range slices.Sorted(maps.Keys(s.DataSources)) {
		typ := m.DataSources[source]
		if typ != nil && (typ.Unsupported != "" || typ.Results != "") {
			continue
		}
		list := ours.ListOf[typ.target(source)]
		if ours.Lists[list] == nil {
			continue
		}
		attrs := s.DataSources[source].Attributes
		for _, name := range slices.Sorted(maps.Keys(attrs)) {
			if !attrs[name].Configurable || name == "custom_fields" || name == "custom_field_filters" {
				continue
			}
			if m.Everywhere[name].Drop != "" || (typ != nil && typ.Attributes[name].Drop != "") {
				continue
			}
			key := name
			if typ != nil && typ.Filters[name] != "" {
				key = typ.Filters[name]
			}
			if _, ok := ours.Lists[list].FilterFor(key); !ok {
				t.Errorf("%s.%s becomes the filter %s, which %s does not take", source, name, key, list)
			}
		}
	}
}

// TestProviderOptionsMapped checks every provider setting is kept or dropped
// with a reason.
func TestProviderOptionsMapped(t *testing.T) {
	eachSource(t, func(t *testing.T, m *Mapping, _ *Schema, s *snapshot) { testProviderOptionsMapped(t, m, s) })
}

func testProviderOptionsMapped(t *testing.T, m *Mapping, s *snapshot) {
	options := map[string]bool{
		"server_url": true, "api_token": true, "allow_insecure_https": true, "ca_cert_file": true,
		"headers": true, "request_timeout": true, "default_tags": true, "skip_version_check": true,
	}
	for _, o := range s.ProviderOptions {
		if r, ok := m.Provider[o]; !options[o] && (!ok || r.Drop == "") {
			t.Errorf("provider option %s has no mapping", o)
		}
	}
}

// TestMovesAgree checks the provider accepts moved state from exactly the
// types the mappings rename, across every community release line.
func TestMovesAgree(t *testing.T) {
	all, _ := sources(t)
	want := map[string][]string{}
	for _, src := range all {
		for source, typ := range src.m.Resources {
			targets := []string{typ.target(source)}
			if typ.By != "" || len(typ.ByParent) > 0 {
				targets = nil
				for _, v := range typ.Variants {
					targets = append(targets, v.target(source))
				}
			}
			for _, target := range targets {
				name := strings.TrimPrefix(target, "netbox_")
				if typ.Unsupported == "" && target != source && !slices.Contains(want[name], source) {
					want[name] = append(want[name], source)
				}
			}
		}
	}
	got := provider.ForeignMoveSources()
	for _, v := range want {
		sort.Strings(v)
	}
	for name := range want {
		if !slices.Equal(want[name], got[name]) {
			t.Errorf("%s: the mappings move %v, the provider accepts %v", name, want[name], got[name])
		}
	}
	for name := range got {
		if _, ok := want[name]; !ok {
			t.Errorf("%s: the provider accepts moves no mapping writes", name)
		}
	}
}

// TestAllocationsAgree checks the provider carries over the same allocation
// sources that the mappings map into allocate_from.
func TestAllocationsAgree(t *testing.T) {
	all, _ := sources(t)
	for source, from := range provider.ForeignAllocations() {
		for theirs, ours := range from {
			mapped := false
			for _, src := range all {
				if typ := src.m.Resources[source]; typ != nil && typ.Attributes[theirs].To == "allocate_from."+ours {
					mapped = true
				}
			}
			if !mapped {
				t.Errorf("%s.%s: the provider carries it to allocate_from.%s, which no mapping writes", source, theirs, ours)
			}
		}
	}
	for _, src := range all {
		for source, typ := range src.m.Resources {
			for theirs, r := range typ.Attributes {
				if r.Root() == "allocate_from" && provider.ForeignAllocations()[source][theirs] == "" {
					t.Errorf("%s.%s: the %s mapping maps it to %s, which the provider does not carry over", source, theirs, src.m.Version, r.To)
				}
			}
		}
	}
}

// TestSlugs checks that wherever this provider requires a slug, one can be made
// for a block that leaves it out, as the community provider made one: from the
// attribute that becomes the field the data model says a slug is filled from.
func TestSlugs(t *testing.T) {
	eachSource(t, testSlugs)
}

func testSlugs(t *testing.T, m *Mapping, ours *Schema, s *snapshot) {
	rw := NewRewriter(m, ours)
	for _, source := range slices.Sorted(maps.Keys(s.Resources)) {
		typ := m.Resources[source]
		if typ != nil && (typ.Unsupported != "" || typ.By != "" || len(typ.ByParent) > 0) {
			continue
		}
		target := typ.target(source)
		if !ours.Resources[target]["slug"].Required {
			continue
		}
		from := ours.SlugSource[target]
		if from == "" {
			t.Errorf("%s: %s requires a slug, and the data model names no field to make one from", source, target)
			continue
		}
		p := &plan{source: source, target: target, typ: typ}
		found := false
		for name := range s.Resources[source].Attributes {
			r, ok := rw.resolve(p, name, ours.Resources[target])
			found = found || (ok && r.Drop == "" && r.To == from)
		}
		if !found {
			t.Errorf("%s: no attribute becomes %s's %s, to make a slug from", source, target, from)
		}
	}
	for in, want := range map[string]string{"My Site 1": "my-site-1", "Ops & Support -- Team": "ops-support-team", " -edge- ": "edge"} {
		if got := slugOf(in); got != want {
			t.Errorf("slugOf(%q) = %q, want %q", in, got, want)
		}
	}
}

// TestReferenceNotesPointAtTheReference checks that a note about a reference
// names the file and line of the reference, not of the block it refers to,
// after the rewrite commented out a block before it.
func TestReferenceNotesPointAtTheReference(t *testing.T) {
	m, ours := load(t)
	rw := NewRewriter(m, ours)
	res, err := rw.Module("m", map[string][]byte{
		"m/main.tf": []byte("resource \"netbox_token\" \"ci\" {\n  user_id = 1\n}\n"),
		"m/outputs.tf": []byte("resource \"netbox_device_tag\" \"t\" {\n  device_id = 1\n  tag       = \"a\"\n}\n\n" +
			"output \"ci_token\" {\n  value = netbox_token.ci.key\n}\n"),
	})
	if err != nil {
		t.Fatal(err)
	}
	for _, n := range res.Notes {
		if strings.Contains(n.Message, "a reference to key") {
			if n.File != "m/outputs.tf" || n.Line != 7 {
				t.Errorf("note at %s:%d, want m/outputs.tf:7", n.File, n.Line)
			}
			return
		}
	}
	t.Fatalf("no note for the reference to key in %v", res.Notes)
}

// TestRewrite compares each testdata/rewrite case with its golden output.
// Run with -update to rewrite the golden files after checking the change.
func TestRewrite(t *testing.T) {
	_, ours := load(t)
	cases, err := filepath.Glob(filepath.Join("testdata", "rewrite", "*", "input.tf"))
	if err != nil || len(cases) == 0 {
		t.Fatalf("no cases: %v", err)
	}
	for _, input := range cases {
		dir := filepath.Dir(input)
		t.Run(filepath.Base(dir), func(t *testing.T) {
			src, err := os.ReadFile(input)
			if err != nil {
				t.Fatal(err)
			}
			// A case chooses its mapping as netbox-migrate does, from its
			// version constraint.
			major, _ := DetectMajor(map[string][]byte{input: src})
			if major == 0 {
				major = 5
			}
			m, err := MappingFor(major)
			if err != nil {
				t.Fatal(err)
			}
			res, err := NewRewriter(m, ours).Module(dir, map[string][]byte{input: src})
			if err != nil {
				t.Fatal(err)
			}
			var notes strings.Builder
			for _, n := range res.Notes {
				notes.WriteString(n.String() + "\n")
			}
			for _, r := range res.Removals {
				notes.WriteString("state rm " + r + "\n")
			}
			golden := map[string][]byte{
				"output.tf": res.Files[input],
				"moved.tf":  res.Files[filepath.Join(dir, MovedFile)],
				"notes.txt": []byte(notes.String()),
			}
			for name, got := range golden {
				path := filepath.Join(dir, name)
				if *update {
					if err := os.WriteFile(path, got, 0o644); err != nil {
						t.Fatal(err)
					}
					continue
				}
				want, _ := os.ReadFile(path)
				if string(want) != string(got) {
					t.Errorf("%s differs from the golden file; run with -update after checking:\n%s", name, got)
				}
			}
		})
	}
}
