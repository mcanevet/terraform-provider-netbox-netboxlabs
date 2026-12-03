package provider

import (
	"context"
	"encoding/json"
	"maps"
	"os"
	"path/filepath"
	"slices"
	"strings"
	"testing"

	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	rschema "github.com/hashicorp/terraform-plugin-framework/resource/schema"
	"github.com/hashicorp/terraform-plugin-framework/tfsdk"
	"github.com/hashicorp/terraform-plugin-framework/types"
	"github.com/hashicorp/terraform-plugin-go/tfprotov6"
	"github.com/hashicorp/terraform-plugin-go/tftypes"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

// secretWords mirrors SECRET_WORDS in tooling/compile_ir.py.
var secretWords = []string{"credential", "credentials", "key", "passphrase", "passwd", "password", "psk", "secret", "token"}

// TestSecretsClassified repeats compile_ir.py's guard: a field whose name
// suggests a secret is either a secret or reviewed as not one in
// schema/operations.yaml. The review list is not part of the generated model,
// so the test reads it from build/ir.json and skips when that file is absent.
// AGENTS.md says how to classify one.
func TestSecretsClassified(t *testing.T) {
	doc := loadIR(t)
	notSecrets := reviewedNotSecrets(t)
	for _, m := range doc.Sorted() {
		for _, f := range m.Ordered {
			looks := slices.ContainsFunc(strings.Split(f.API, "_"), func(p string) bool { return slices.Contains(secretWords, p) })
			if looks && !f.Secret && !slices.Contains(notSecrets, m.Name+"."+f.Name) {
				t.Errorf("%s.%s looks like a secret; classify it in schema/operations.yaml", m.Name, f.Name)
			}
		}
	}
}

func reviewedNotSecrets(t *testing.T) []string {
	t.Helper()
	raw, err := os.ReadFile(filepath.Join("..", "..", "build", "ir.json"))
	if err != nil {
		t.Skip("build/ir.json is absent; the secret-name review runs when the model is compiled")
	}
	var doc struct {
		NotSecrets []string `json:"not_secrets"`
	}
	if err := json.Unmarshal(raw, &doc); err != nil {
		t.Fatal(err)
	}
	return doc.NotSecrets
}

// TestSecretSchemas checks every secret follows HashiCorp's convention.
func TestSecretSchemas(t *testing.T) {
	doc := loadIR(t)
	seen := 0
	for _, m := range doc.Sorted() {
		for _, f := range m.Ordered {
			if !f.Secret {
				continue
			}
			seen++
			attrs := resourceSchema(doc, m).Attributes
			name := m.TypeName + "." + f.Attr
			if !f.Writable() {
				if a, ok := attrs[f.Attr].(rschema.StringAttribute); !ok || !a.Sensitive {
					t.Errorf("%s: a read-only secret should be a sensitive string", name)
				}
				continue
			}
			wo, ok := attrs[woAttr(f)].(rschema.StringAttribute)
			if !ok || !wo.WriteOnly || !wo.Sensitive || !strings.HasSuffix(woAttr(f), "_wo") {
				t.Errorf("%s: %s should be a sensitive write-only string", name, woAttr(f))
			}
			if v, ok := attrs[woVersionAttr(f)].(rschema.Int64Attribute); !ok || !v.Optional {
				t.Errorf("%s: %s should be an optional number", name, woVersionAttr(f))
			}
			if f.WriteOnly {
				continue
			}
			if plain, ok := attrs[f.Attr].(rschema.StringAttribute); !ok || !plain.Sensitive || plain.WriteOnly {
				t.Errorf("%s: should be a sensitive, readable string", name)
			}
			if m.DataSource && !dataSourceSchema(m).Attributes[f.Attr].IsSensitive() {
				t.Errorf("%s: the data source should mark it sensitive", name)
			}
		}
	}
	if seen == 0 {
		t.Fatal("no secrets in the IR")
	}
}

// TestSecretToSend checks a secret goes out on create, and on update only
// when its version attribute changes.
func TestSecretToSend(t *testing.T) {
	f := &ir.Field{Attr: "preshared_key", Secret: true, Kind: "string"}
	cfg := map[string]attr.Value{"preshared_key_wo": types.StringValue("s3cret")}
	version := func(n int64) map[string]attr.Value {
		return map[string]attr.Value{"preshared_key_wo_version": types.Int64Value(n)}
	}
	if _, send := secretToSend(f, version(1), nil, cfg); !send {
		t.Error("create should send the secret")
	}
	if _, send := secretToSend(f, version(1), version(1), cfg); send {
		t.Error("an update with the same version should not send it")
	}
	if v, send := secretToSend(f, version(2), version(1), cfg); !send || !v.Equal(types.StringValue("s3cret")) {
		t.Error("an update with a new version should send it")
	}
	if _, send := secretToSend(f, version(1), nil, map[string]attr.Value{}); send {
		t.Error("nothing configured, nothing to send")
	}
}

// TestReadOnlySecret checks a secret nothing can write, such as a token's
// plaintext returned once, is only hidden: it gets no write-only form.
func TestReadOnlySecret(t *testing.T) {
	f := &ir.Field{Attr: "token", Kind: "string", Secret: true, ReadOnly: true}
	if got := secretAttributes(f, false); len(got) != 0 {
		t.Errorf("a read-only secret gained %v", slices.Collect(maps.Keys(got)))
	}
	at := map[string]attr.Type{}
	secretTypes(f, at)
	values := map[string]attr.Value{"token": types.StringValue("nbt_x")}
	secretState(f, values, nil, map[string]bool{"token": true})
	if len(at) != 0 || len(values) != 1 {
		t.Errorf("a read-only secret's state changed: %v %v", at, values)
	}
}

// TestTokenPlaintextKept checks a token's plaintext, which NetBox returns only
// in the create response, survives the reads that return it as null.
func TestTokenPlaintextKept(t *testing.T) {
	doc := loadIR(t)
	r := genericResourceFor(doc, doc.Models["NetBoxToken"])
	created := map[string]any{"id": float64(7), "key": "abc", "token": "nbt_abc.s3cret"}
	values, _, err := r.state(created, nil, nil)
	if err != nil {
		t.Fatal(err)
	}
	if !values["token"].Equal(types.StringValue("nbt_abc.s3cret")) {
		t.Fatalf("the create response's token should be stored, got %v", values["token"])
	}
	read := map[string]any{"id": float64(7), "key": "abc", "token": nil}
	again, _, err := r.state(read, values, nil)
	if err != nil {
		t.Fatal(err)
	}
	if !again["token"].Equal(types.StringValue("nbt_abc.s3cret")) {
		t.Errorf("a read returning null should keep the token, got %v", again["token"])
	}
	imported, _, err := r.state(read, nil, nil)
	if err != nil {
		t.Fatal(err)
	}
	if !imported["token"].IsNull() {
		t.Errorf("an import has no token to keep, got %v", imported["token"])
	}
}

// TestPlanRefills checks port_mappings, which NetBox fills again from ports
// and protocol, is unknown in a plan that changes them and kept otherwise.
func TestPlanRefills(t *testing.T) {
	doc := loadIR(t)
	r := genericResourceFor(doc, doc.Models["NetBoxService"])
	ports := func(n ...int64) attr.Value {
		var elems []attr.Value
		for _, p := range n {
			elems = append(elems, types.Int64Value(p))
		}
		v, _ := types.ListValue(types.Int64Type, elems)
		return v
	}
	mappings, _ := types.ListValue(types.StringType, []attr.Value{types.StringValue("tcp/22")})
	prior := map[string]attr.Value{"ports": ports(22), "protocol": types.StringValue("tcp"), "port_mappings": mappings}
	configured := map[string]attr.Value{"ports": ports(22, 2222), "port_mappings": types.ListNull(types.StringType)}

	planned := map[string]attr.Value{"ports": ports(22, 2222), "protocol": types.StringValue("tcp"), "port_mappings": mappings}
	if !r.planRefills(planned, configured, prior, false) || !planned["port_mappings"].IsUnknown() {
		t.Errorf("changing ports should leave port_mappings unknown, got %v", planned["port_mappings"])
	}
	planned = map[string]attr.Value{"ports": ports(22), "protocol": types.StringValue("tcp"), "port_mappings": mappings}
	if r.planRefills(planned, configured, prior, false) || !planned["port_mappings"].Equal(mappings) {
		t.Errorf("unchanged ports should keep port_mappings, got %v", planned["port_mappings"])
	}
	configured["port_mappings"] = mappings
	planned = map[string]attr.Value{"ports": ports(22, 2222), "port_mappings": mappings}
	if r.planRefills(planned, configured, prior, false) {
		t.Error("a configured port_mappings is the configuration's, not NetBox's")
	}
}

// TestForeignStateAdopted checks state the community provider wrote, at its
// own schema versions, is adopted with only its ID.
func TestForeignStateAdopted(t *testing.T) {
	doc := loadIR(t)
	m := doc.Models["NetBoxSite"]
	r := genericResourceFor(doc, m)
	sch := resourceSchema(doc, m)
	upgraders := r.UpgradeState(context.Background())
	for _, v := range []int64{0, 1, 2} {
		u, ok := upgraders[v]
		if !ok {
			t.Fatalf("no upgrader for version %d", v)
		}
		resp := &resource.UpgradeStateResponse{State: tfsdk.State{Schema: sch, Raw: tftypes.NewValue(sch.Type().TerraformType(context.Background()), nil)}}
		u.StateUpgrader(context.Background(), resource.UpgradeStateRequest{
			RawState: &tfprotov6.RawState{JSON: []byte(`{"id":"42","name":"ams1","region_id":7,"tags":["a"]}`)},
		}, resp)
		if resp.Diagnostics.HasError() {
			t.Fatalf("version %d: %v", v, resp.Diagnostics)
		}
		var id types.Int64
		var name types.String
		resp.State.GetAttribute(context.Background(), path.Root("id"), &id)
		resp.State.GetAttribute(context.Background(), path.Root("name"), &name)
		if id.ValueInt64() != 42 || !name.IsNull() {
			t.Errorf("version %d: got id %s and name %s, want 42 and null", v, id, name)
		}
	}
	if _, ours := upgraders[schemaVersion]; ours {
		t.Error("our own version must not be upgraded as foreign state")
	}
}

func loadIR(t *testing.T) *ir.IR {
	t.Helper()
	doc, err := ir.Load()
	if err != nil {
		t.Fatal(err)
	}
	return doc
}
