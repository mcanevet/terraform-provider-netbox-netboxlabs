package provider

import (
	"context"
	"crypto/rand"
	"encoding/json"
	"fmt"
	"maps"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"sort"
	"strings"
	"testing"

	"github.com/hashicorp/hcl/v2"
	"github.com/hashicorp/hcl/v2/hclwrite"
	"github.com/hashicorp/terraform-plugin-framework/providerserver"
	"github.com/hashicorp/terraform-plugin-go/tfprotov6"
	"github.com/hashicorp/terraform-plugin-testing/helper/resource"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

var testProviders = map[string]func() (tfprotov6.ProviderServer, error){
	"netbox": providerserver.NewProtocol6WithError(New("acc")()),
}

// TestAccResources applies every resource's fixture, requires the plan
// afterwards to be empty, imports the result back by ID and compares it with
// what was applied, then destroys it all.
//
// The fixtures in testdata/<series>/configs are recorded against a live NetBox by
// tooling/fixtures.py. Tests run one at a time: fixtures can share values
// for unique numeric fields, which parallel runs would collide on.
func TestAccResources(t *testing.T) {
	doc, err := ir.Load()
	if err != nil {
		t.Fatal(err)
	}
	if v := os.Getenv("NETBOX_VERSION"); v != "" {
		// tooling/coverage.py reads this to say what the results were run on.
		t.Logf("acceptance tests against NetBox %s", v)
	}
	byType := map[string]*ir.Model{}
	for _, m := range doc.Models {
		byType[m.TypeName] = m
	}

	version, series := netboxVersion(t), netboxSeries(t)
	files, err := filepath.Glob(filepath.Join("testdata", series, "configs", "*.tf"))
	if err != nil {
		t.Fatal(err)
	}
	if len(files) == 0 {
		t.Skipf("no fixtures recorded for NetBox %s", series)
	}
	sort.Strings(files)

	for _, file := range files {
		typeName := strings.TrimSuffix(filepath.Base(file), ".tf")
		model := byType[typeName]
		if model == nil {
			t.Errorf("%s: no model in the IR", file)
			continue
		}
		raw, err := os.ReadFile(file)
		if err != nil {
			t.Fatal(err)
		}
		t.Run(typeName, func(t *testing.T) {
			skipForNetBoxBug(t, version)
			config := strings.ReplaceAll(string(raw), "zzconformance", uniquePrefix())
			address := "netbox_" + typeName + ".subject"
			steps := []resource.TestStep{
				{Config: config},
				{
					Config:                  config,
					ResourceName:            address,
					ImportState:             true,
					ImportStateVerify:       true,
					ImportStateVerifyIgnore: importIgnore(model),
				},
			}
			resource.Test(t, resource.TestCase{
				ProtoV6ProviderFactories: testProviders,
				Steps:                    append(steps, laterSteps(doc, model, config)...),
			})
		})
	}
}

// TestAccClearing creates each resource with every optional field the fixture
// factory could set together, from testdata/<series>/fullest, then removes
// those fields from its configuration. The plan after each apply must be
// empty, so NetBox has to clear each one, or restore its default.
func TestAccClearing(t *testing.T) {
	doc, err := ir.Load()
	if err != nil {
		t.Fatal(err)
	}
	byType := map[string]*ir.Model{}
	for _, m := range doc.Models {
		byType[m.TypeName] = m
	}
	version, series := netboxVersion(t), netboxSeries(t)
	files, _ := filepath.Glob(filepath.Join("testdata", series, "fullest", "*.tf"))
	if len(files) == 0 {
		t.Skipf("no fullest fixtures recorded for NetBox %s", series)
	}
	sort.Strings(files)
	for _, file := range files {
		typeName := strings.TrimSuffix(filepath.Base(file), ".tf")
		full, err := os.ReadFile(file)
		if err != nil {
			t.Fatal(err)
		}
		minimal, err := os.ReadFile(filepath.Join("testdata", series, "configs", typeName+".tf"))
		if err != nil || byType[typeName] == nil {
			t.Errorf("%s: a fullest fixture needs the resource's fixture and model", typeName)
			continue
		}
		model := byType[typeName]
		t.Run(typeName, func(t *testing.T) {
			skipForNetBoxBug(t, version)
			prefix := uniquePrefix()
			config := keptByNetBox(model, version, typeName, strings.ReplaceAll(string(full), "zzconformance", prefix))
			if missing := lacking(typeName, config, string(minimal)); len(missing) > 0 {
				t.Skipf("the fullest fixture meets a NetBox rule with other fields than the fixture, and so lacks %s",
					strings.Join(missing, ", "))
			}
			cleared, removed := withoutOptional(doc, model, version, typeName, config, string(minimal))
			if len(removed) == 0 {
				t.Skip("the fullest fixture sets nothing the fixture does not")
			}
			resource.Test(t, resource.TestCase{
				ProtoV6ProviderFactories: testProviders,
				Steps:                    []resource.TestStep{{Config: config}, {Config: cleared}},
			})
		})
	}
}

// withoutOptional is config with the subject's attributes that the minimal
// fixture leaves out removed, and the attributes it removed. Two kinds stay:
// one NetBox offers no way to clear, whose removal the provider refuses to
// plan, and one NetBox can fill in, which left out keeps its value, and whose
// reference must stay so that Terraform still destroys the subject first.
func withoutOptional(doc *ir.IR, m *ir.Model, v ir.Version, typeName, config, minimal string) (string, []string) {
	keep := map[string]bool{}
	if subject := subjectBody(typeName, minimal); subject != nil {
		for name := range subject.Attributes() {
			keep[name] = true
		}
	}
	file, diags := hclwrite.ParseConfig([]byte(config), "fullest.tf", hcl.InitialPos)
	if diags.HasErrors() {
		return config, nil
	}
	var removed []string
	if subject := subjectOf(typeName, file); subject != nil {
		for _, name := range slices.Sorted(maps.Keys(subject.Attributes())) {
			if f := fieldByAttr(m, name); f != nil {
				md, _ := fieldMode(doc, m, f)
				_, clears := clearValue(f, v)
				if md == modeOptionalComputed || (md == modeOptional && !clears) {
					keep[name] = true
				}
			}
			if !keep[name] {
				subject.RemoveAttribute(name)
				removed = append(removed, name)
			}
		}
	}
	return string(hclwrite.Format(file.Bytes())), removed
}

// keptByNetBox is config without the subject's attributes this NetBox would
// not keep as written: one it does not take on this version, one it clears
// unless a companion is set, and one it overwrites from another field the
// subject sets. The fixture factory's fullest write, recorded on the series'
// newest release, can set any of them, as NetBox accepts them.
func keptByNetBox(m *ir.Model, v ir.Version, typeName, config string) string {
	file, diags := hclwrite.ParseConfig([]byte(config), "fullest.tf", hcl.InitialPos)
	subject := subjectOf(typeName, file)
	if diags.HasErrors() || subject == nil {
		return config
	}
	set := subject.Attributes()
	sets := func(field string) bool {
		f := m.FieldByName(field)
		return f != nil && set[f.Attr] != nil
	}
	for _, f := range m.Ordered {
		if set[f.Attr] == nil {
			continue
		}
		undone := !f.WritableOn(v) || (len(f.ClearedWithout) > 0 && !slices.ContainsFunc(f.ClearedWithout, sets))
		for _, s := range f.Supplied {
			source, _, _ := strings.Cut(s.From, ".")
			undone = undone || (s.Overwrites && sets(source))
		}
		if undone {
			subject.RemoveAttribute(f.Attr)
		}
	}
	return string(hclwrite.Format(file.Bytes()))
}

// lacking is the minimal fixture's subject attributes that config's subject
// does not set.
func lacking(typeName, config, minimal string) []string {
	full, least := subjectBody(typeName, config), subjectBody(typeName, minimal)
	if full == nil || least == nil {
		return nil
	}
	var out []string
	for _, name := range slices.Sorted(maps.Keys(least.Attributes())) {
		if full.GetAttribute(name) == nil {
			out = append(out, name)
		}
	}
	return out
}

func fieldByAttr(m *ir.Model, attr string) *ir.Field {
	for _, f := range m.Ordered {
		if f.Attr == attr {
			return f
		}
	}
	return nil
}

func subjectBody(typeName, config string) *hclwrite.Body {
	file, diags := hclwrite.ParseConfig([]byte(config), "fixture.tf", hcl.InitialPos)
	if diags.HasErrors() {
		return nil
	}
	return subjectOf(typeName, file)
}

func subjectOf(typeName string, file *hclwrite.File) *hclwrite.Body {
	for _, b := range file.Body().Blocks() {
		if b.Type() == "resource" && slices.Equal(b.Labels(), []string{"netbox_" + typeName, "subject"}) {
			return b.Body()
		}
	}
	return nil
}

// laterSteps read the subject back through both data sources, then set and
// clear its description: an update in place, and a clear NetBox must honour.
func laterSteps(doc *ir.IR, m *ir.Model, config string) []resource.TestStep {
	address := "netbox_" + m.TypeName + ".subject"
	var reads strings.Builder
	var checks []resource.TestCheckFunc
	if m.DataSource {
		fmt.Fprintf(&reads, "\ndata %q \"read\" {\n  id = %s.id\n}\n", "netbox_"+m.TypeName, address)
		checks = append(checks, resource.TestCheckResourceAttrPair("data.netbox_"+m.TypeName+".read", "id", address, "id"))
	}
	if m.ListName != "" {
		list := "data.netbox_" + m.ListName + ".list"
		if _, byID := m.FilterFor("id"); byID {
			fmt.Fprintf(&reads, "\ndata %q \"list\" {\n  filters = { id = [%s.id] }\n}\n", "netbox_"+m.ListName, address)
			checks = append(checks,
				resource.TestCheckResourceAttr(list, "results.#", "1"),
				resource.TestCheckResourceAttrPair(list, "results.0.id", address, "id"))
		} else {
			// An endpoint that takes no filters lists everything visible.
			fmt.Fprintf(&reads, "\ndata %q \"list\" {\n  depends_on = [%s]\n}\n", "netbox_"+m.ListName, address)
			checks = append(checks, resource.TestCheckResourceAttrWith(list, "results.#", func(v string) error {
				if v == "0" {
					return fmt.Errorf("the list is empty, but holds at least the subject")
				}
				return nil
			}))
		}
	}

	var steps []resource.TestStep
	if len(checks) > 0 {
		steps = append(steps, resource.TestStep{Config: config + reads.String(), Check: resource.ComposeAggregateTestCheckFunc(checks...)})
	}
	if f := describable(doc, m); f != nil && !subjectSets(config, f.Attr) {
		described := strings.Replace(config, fmt.Sprintf("resource %q \"subject\" {\n", "netbox_"+m.TypeName),
			fmt.Sprintf("resource %q \"subject\" {\n  %s = \"Set by the acceptance test.\"\n", "netbox_"+m.TypeName, f.Attr), 1)
		steps = append(steps,
			resource.TestStep{Config: described, Check: resource.TestCheckResourceAttr(address, f.Attr, "Set by the acceptance test.")},
			resource.TestStep{Config: config, Check: resource.TestCheckNoResourceAttr(address, f.Attr)},
		)
	}
	return steps
}

// describable is the model's description field, if every supported NetBox
// lets Terraform set and clear it.
func describable(doc *ir.IR, m *ir.Model) *ir.Field {
	for _, f := range m.Ordered {
		if f.API == "description" && f.Kind == "string" && f.Writable() && !f.Required && len(f.RequiredIn) == 0 &&
			len(f.WritableIn) == 0 && f.Since == doc.NetBoxVersions[0] && f.Until == "" && !f.ServerFilled &&
			f.Clear != "unsupported" && len(f.ClearByVersion) == 0 {
			return f
		}
	}
	return nil
}

// subjectSets reports whether the fixture's subject already sets an attribute.
func subjectSets(config, attr string) bool {
	_, subject, _ := strings.Cut(config, "\"subject\" {")
	return regexp.MustCompile(`(?m)^\s*` + regexp.QuoteMeta(attr) + `\s*=`).MatchString(subject)
}

// importIgnore lists attributes an import cannot reproduce exactly. JSON and
// values NetBox normalises are kept as the configuration wrote them, which an
// import has no configuration to recover, and write-only values are never
// read back.
func importIgnore(m *ir.Model) []string {
	var out []string
	for _, f := range m.Ordered {
		// Stripping whitespace leaves the fixtures' values as written, so only
		// the steps that rewrite them (case, MAC form, "" to null) are skipped.
		normalised := false
		for _, step := range f.Normalisation {
			normalised = normalised || step != "strip"
		}
		// A response-only secret, such as a token's plaintext, comes only with
		// the create, so an import cannot read it.
		if f.Kind == "json" || f.Kind == "json_list" || f.WriteOnly || normalised || (f.ResponseOnly && f.Secret) {
			out = append(out, f.Attr)
		}
		// An import has the uploaded file's URL, but not the local path or hash.
		if isUpload(f) {
			out = append(out, f.Attr, shaAttr(f))
		}
	}
	return out
}

// uniquePrefix has the same length as the fixtures' "zzconformance", so
// synthesised names stay within the same length limits.
func uniquePrefix() string {
	const alphabet = "abcdefghijklmnopqrstuvwxyz0123456789"
	b := make([]byte, 11)
	_, _ = rand.Read(b)
	for i := range b {
		b[i] = alphabet[int(b[i])%len(alphabet)]
	}
	return "tf" + string(b)
}

// TestFixtureReport keeps the fixture report and the configs in step, so a
// fixture cannot quietly go missing from the suite.
func TestFixtureReport(t *testing.T) {
	reports, err := filepath.Glob(filepath.Join("testdata", "*", "fixtures.json"))
	if err != nil || len(reports) == 0 {
		t.Skip("no fixture report yet")
	}
	for _, path := range reports {
		data, err := os.ReadFile(path)
		if err != nil {
			t.Fatal(err)
		}
		var report map[string]struct {
			Status  string `json:"status"`
			Fullest struct {
				Status string `json:"status"`
			} `json:"fullest"`
		}
		if err := json.Unmarshal(data, &report); err != nil {
			t.Fatal(err)
		}
		for typeName, entry := range report {
			for dir, status := range map[string]string{"configs": entry.Status, "fullest": entry.Fullest.Status} {
				_, err := os.Stat(filepath.Join(filepath.Dir(path), dir, typeName+".tf"))
				if (status == "fixture") != (err == nil) {
					t.Errorf("%s: %s says %s is %q but the file %s", typeName, path, dir, status,
						map[bool]string{true: "exists", false: "is missing"}[err == nil])
				}
			}
		}
	}
}

// netboxVersion is the NetBox the acceptance tests run against:
// NETBOX_VERSION from testing/.env, or NetBox's own status. Without TF_ACC
// there is no NetBox to ask, so the test is skipped, as the testing framework
// would skip it.
func netboxVersion(t *testing.T) ir.Version {
	t.Helper()
	if os.Getenv("TF_ACC") == "" {
		t.Skip("set TF_ACC to run acceptance tests")
	}
	s := os.Getenv("NETBOX_VERSION")
	if s == "" {
		out, err := testClient(t).Do(context.Background(), "GET", "status/", nil, nil)
		if err != nil {
			t.Fatalf("reading NetBox's version: %v", err)
		}
		s, _ = objectField(out, "netbox-version").(string)
	}
	v, err := ir.ParseVersion(s)
	if err != nil {
		t.Fatal(err)
	}
	return v
}

// netboxSeries is the minor series of the NetBox the acceptance tests run
// against, whose fixtures they use.
func netboxSeries(t *testing.T) string {
	t.Helper()
	v := netboxVersion(t)
	return fmt.Sprintf("%d.%d", v[0], v[1])
}

// netboxBugs are NetBox bugs that break a test on the releases before the one
// that fixed them, as docs/guides/known-netbox-issues.md lists them.
var netboxBugs = []struct{ test, fixedIn, bug string }{
	{"TestAccResources/custom_field_choice_set", "4.6.2", "creating a choice set with base choices fails (netbox#22325)"},
	{"TestAccResources/table_config", "4.6.1", "creating a table config without ordering fails"},
	{"TestAccClearing/custom_field_choice_set", "4.6.2", "creating a choice set with base choices fails (netbox#22325)"},
	{"TestAccClearing/table_config", "4.6.1", "a table config without ordering fails"},
	{"TestAccTokenPlaintext", "4.6.1", "a new token's secret is not returned (netbox#22081)"},
	{"TestAccTokenVersionKept", "4.6.1", "a new token's secret is not returned (netbox#22081)"},
}

// skipForNetBoxBug skips the test if a NetBox bug breaks it on this NetBox.
func skipForNetBoxBug(t *testing.T, v ir.Version) {
	t.Helper()
	for _, b := range netboxBugs {
		fixed, _ := ir.ParseVersion(b.fixedIn)
		if b.test == t.Name() && v.Less(fixed) {
			t.Skipf("on NetBox %s, %s; fixed in NetBox %s", v, b.bug, b.fixedIn)
		}
	}
}
