package provider

import (
	"context"
	"encoding/json"
	"fmt"
	"slices"

	"github.com/hashicorp/terraform-plugin-framework-jsontypes/jsontypes"
	"github.com/hashicorp/terraform-plugin-framework-validators/int64validator"
	"github.com/hashicorp/terraform-plugin-framework-validators/stringvalidator"
	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/diag"
	"github.com/hashicorp/terraform-plugin-framework/path"
	rschema "github.com/hashicorp/terraform-plugin-framework/resource/schema"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/int64planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/schema/validator"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

// Secrets follow HashiCorp's convention (design/secrets.md). A secret NetBox
// never returns is write-only under its own attribute, named <name>_wo by
// compile_ir.py. A secret NetBox returns keeps its name, marked sensitive,
// beside a write-only <name>_wo. Either way <wo>_version sends a new value,
// because Terraform never stores a write-only value and so cannot see it
// change.

// woAttr is the write-only attribute that carries a secret.
func woAttr(f *ir.Field) string {
	if f.WriteOnly {
		return f.Attr
	}
	return f.Attr + "_wo"
}

// woVersionAttr is the attribute whose change sends the write-only value.
func woVersionAttr(f *ir.Field) string { return woAttr(f) + "_version" }

// hasWriteOnlyForm reports whether a secret takes the convention's
// write-only attributes; a read-only one is only marked sensitive.
func hasWriteOnlyForm(f *ir.Field) bool { return f.Secret && f.Writable() }

// hasWriteOnlyAlternative reports whether a secret NetBox returns has a
// write-only <name>_wo beside it.
func hasWriteOnlyAlternative(f *ir.Field) bool { return hasWriteOnlyForm(f) && !f.WriteOnly }

// secretAttributes are the attributes the convention adds beside a secret.
// For a secret NetBox takes only when creating the object, fixed, sending a
// new value means replacing the object.
func secretAttributes(f *ir.Field, fixed bool) map[string]rschema.Attribute {
	out := map[string]rschema.Attribute{}
	if !hasWriteOnlyForm(f) {
		return out
	}
	wo, version := woAttr(f), woVersionAttr(f)
	send := fmt.Sprintf("Change `%s` to send a new value.", version)
	if fixed {
		send = fmt.Sprintf("NetBox takes it only when creating the object, so changing `%s` replaces the object.", version)
	}
	if !f.WriteOnly {
		a := rschema.StringAttribute{
			Optional: true, WriteOnly: true, Sensitive: true,
			MarkdownDescription: fmt.Sprintf("Write-only alternative to `%s`: sent to NetBox, never stored in Terraform's "+
				"plan or state. Requires Terraform 1.11 or later. %s", f.Attr, send),
			Validators: []validator.String{stringvalidator.ConflictsWith(path.MatchRoot(f.Attr))},
		}
		if f.Kind == "json" {
			a.CustomType = jsontypes.NormalizedType{}
		}
		out[wo] = a
	}
	v := rschema.Int64Attribute{
		Optional: true,
		MarkdownDescription: fmt.Sprintf("Change this number to send `%s` to NetBox again. Terraform never stores a "+
			"write-only value, so a change to `%s` alone plans nothing.", wo, wo),
		Validators: []validator.Int64{int64validator.AlsoRequires(path.MatchRoot(wo))},
	}
	if fixed {
		v.MarkdownDescription = fmt.Sprintf("Change this number to send `%s` to NetBox again, which replaces the object, "+
			"since NetBox takes it only when creating one. Terraform never stores a write-only value, so a change to `%s` "+
			"alone plans nothing.", wo, wo)
		v.PlanModifiers = []planmodifier.Int64{int64planmodifier.RequiresReplaceIf(sendsSecret,
			"Replaces the object to send the new value.", "Replaces the object to send the new value.")}
	}
	out[version] = v
	return out
}

// sendsSecret reports whether a version attribute's change sends the secret:
// any new value does, while removing the attribute sends nothing.
func sendsSecret(_ context.Context, req planmodifier.Int64Request, resp *int64planmodifier.RequiresReplaceIfFuncResponse) {
	resp.RequiresReplace = !req.PlanValue.IsNull() && !req.PlanValue.Equal(req.StateValue)
}

// secretTypes are the Terraform types of the attributes secretAttributes adds.
func secretTypes(f *ir.Field, at map[string]attr.Type) {
	if !hasWriteOnlyForm(f) {
		return
	}
	if !f.WriteOnly {
		at[woAttr(f)] = attrType(f)
	}
	at[woVersionAttr(f)] = types.Int64Type
}

// writingOnly is the readable secrets whose configuration uses the write-only
// alternative, which the state must then not hold.
func writingOnly(m *ir.Model, cfg map[string]attr.Value) map[string]bool {
	out := map[string]bool{}
	for _, f := range m.Ordered {
		if hasWriteOnlyAlternative(f) && !isNull(cfg[woAttr(f)]) {
			out[f.Attr] = true
		}
	}
	return out
}

// secretToSend is the write-only value a write carries for a secret: always
// on create, and on update only when its version attribute changed.
func secretToSend(f *ir.Field, plan, state, cfg map[string]attr.Value) (attr.Value, bool) {
	v := cfg[woAttr(f)]
	if !known(v) {
		return nil, false
	}
	if state != nil {
		version := woVersionAttr(f)
		if p, s := plan[version], state[version]; p == nil || p.Equal(s) {
			return nil, false
		}
	}
	return v, true
}

// The private state key listing the readable secrets kept out of state, so a
// refresh, which has no configuration to look at, leaves them out too.
const writeOnlyKey = "write_only_secrets"

func saveWritingOnly(ctx context.Context, m *ir.Model, p privateSetter, hidden map[string]bool) diag.Diagnostics {
	if !slices.ContainsFunc(m.Ordered, hasWriteOnlyAlternative) {
		return nil
	}
	names := make([]string, 0, len(hidden))
	for name := range hidden {
		names = append(names, name)
	}
	slices.Sort(names)
	b, err := json.Marshal(names)
	if err != nil {
		var diags diag.Diagnostics
		diags.AddError("Recording write-only secrets", err.Error())
		return diags
	}
	return p.SetKey(ctx, writeOnlyKey, b)
}

func loadWritingOnly(ctx context.Context, p privateGetter) (map[string]bool, diag.Diagnostics) {
	out := map[string]bool{}
	if p == nil {
		return out, nil
	}
	b, diags := p.GetKey(ctx, writeOnlyKey)
	if diags.HasError() || len(b) == 0 {
		return out, diags
	}
	var names []string
	if err := json.Unmarshal(b, &names); err != nil {
		diags.AddError("Reading write-only secrets", err.Error())
		return out, diags
	}
	for _, n := range names {
		out[n] = true
	}
	return out, diags
}

type privateSetter interface {
	SetKey(context.Context, string, []byte) diag.Diagnostics
}

type privateGetter interface {
	GetKey(context.Context, string) ([]byte, diag.Diagnostics)
}

// secretState fills the attributes secretAttributes adds, and nulls a
// readable secret the configuration keeps out of state.
func secretState(f *ir.Field, values, prior map[string]attr.Value, hidden map[string]bool) {
	if !hasWriteOnlyForm(f) {
		return
	}
	if !f.WriteOnly {
		values[woAttr(f)] = nullOf(attrType(f))
		if hidden[f.Attr] {
			values[f.Attr] = nullOf(attrType(f))
		}
	}
	version := woVersionAttr(f)
	v := prior[version]
	if v == nil {
		v = types.Int64Null()
	}
	values[version] = v
}
