package provider

import (
	"context"
	"errors"
	"fmt"
	"maps"
	"slices"
	"strconv"
	"strings"

	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/diag"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	"github.com/hashicorp/terraform-plugin-framework/resource/identityschema"
	"github.com/hashicorp/terraform-plugin-framework/tfsdk"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/client"
	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

var (
	_ resource.ResourceWithConfigure      = (*genericResource)(nil)
	_ resource.ResourceWithImportState    = (*genericResource)(nil)
	_ resource.ResourceWithIdentity       = (*genericResource)(nil)
	_ resource.ResourceWithModifyPlan     = (*genericResource)(nil)
	_ resource.ResourceWithValidateConfig = (*genericResource)(nil)
)

// genericResource manages one NetBox model, described entirely by the IR.
type genericResource struct {
	doc   *ir.IR
	model *ir.Model
	data  *providerData
	otype types.ObjectType
}

type identityModel struct {
	ID types.Int64 `tfsdk:"id"`
}

func newGenericResource(doc *ir.IR, m *ir.Model) resource.Resource { return genericResourceFor(doc, m) }

func genericResourceFor(doc *ir.IR, m *ir.Model) *genericResource {
	return &genericResource{doc: doc, model: m, otype: objectType(m, false)}
}

func (r *genericResource) Metadata(_ context.Context, req resource.MetadataRequest, resp *resource.MetadataResponse) {
	resp.TypeName = req.ProviderTypeName + "_" + r.model.TypeName
}

func (r *genericResource) Schema(_ context.Context, _ resource.SchemaRequest, resp *resource.SchemaResponse) {
	resp.Schema = resourceSchema(r.doc, r.model)
}

func (r *genericResource) IdentitySchema(_ context.Context, _ resource.IdentitySchemaRequest, resp *resource.IdentitySchemaResponse) {
	resp.IdentitySchema = identityschema.Schema{
		Attributes: map[string]identityschema.Attribute{
			"id": identityschema.Int64Attribute{
				RequiredForImport: true,
				Description:       "NetBox's numeric ID for the object, which never changes.",
			},
		},
	}
}

func (r *genericResource) Configure(_ context.Context, req resource.ConfigureRequest, resp *resource.ConfigureResponse) {
	if req.ProviderData == nil {
		return
	}
	data, ok := req.ProviderData.(*providerData)
	if !ok {
		resp.Diagnostics.AddError("Unexpected provider data", fmt.Sprintf("got %T", req.ProviderData))
		return
	}
	r.data = data
}

func (r *genericResource) itemPath(id int64) string {
	return fmt.Sprintf("%s/%d/", r.model.Endpoint, id)
}

func (r *genericResource) Create(ctx context.Context, req resource.CreateRequest, resp *resource.CreateResponse) {
	plan, cfg, diags := r.planAndConfig(ctx, req.Plan.Get, req.Config.Get)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}
	payload, diags := r.payload(plan, nil, cfg)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}
	files, diags := r.uploads(plan, nil, cfg)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}
	endpoint := r.model.Endpoint + "/"
	source, allocating := r.allocation(plan, payload)
	if allocating {
		endpoint = source.path
	}

	var out any
	var err error
	var after func(id int64) (any, error)
	if len(files) > 0 && r.createsWithFiles() {
		fields, deferred := multipartFields(r.model, payload)
		out, err = r.data.client.DoMultipart(ctx, "POST", endpoint, fields, files)
		if len(deferred) > 0 {
			after = func(id int64) (any, error) { return r.data.client.Do(ctx, "PATCH", r.itemPath(id), nil, deferred) }
		}
	} else {
		out, err = r.data.client.Do(ctx, "POST", endpoint, nil, payload)
		if len(files) > 0 {
			after = func(id int64) (any, error) {
				return r.data.client.DoMultipart(ctx, "PATCH", r.itemPath(id), nil, files)
			}
		}
	}
	if err != nil {
		if a := r.model.AllocateFrom; allocating && client.StatusOf(err) == a.ExhaustedStatus {
			resp.Diagnostics.AddAttributeError(path.Root("allocate_from"), "Nothing left to allocate",
				fmt.Sprintf("%s has no free %s that fits: %s", source.name, a.Allocates, err))
			return
		}
		resp.Diagnostics.AddError("Creating "+r.model.TypeName, err.Error())
		return
	}
	hidden := writingOnly(r.model, cfg)
	resp.Diagnostics.Append(saveWritingOnly(ctx, r.model, resp.Private, hidden)...)
	if after != nil {
		created := out
		id, idErr := asInt(objectField(created, "id"))
		if idErr == nil {
			out, err = after(id)
		}
		if idErr != nil || err != nil {
			// The object exists, so record it; the error taints it for the
			// next apply to replace.
			r.store(ctx, created, plan, hidden, false, &resp.State, resp.Identity, &resp.Diagnostics)
			resp.Diagnostics.AddError("Completing "+r.model.TypeName, fmt.Sprintf("NetBox created it, but the write that followed failed: %v", errors.Join(idErr, err)))
			return
		}
	}
	r.store(ctx, out, plan, hidden, true, &resp.State, resp.Identity, &resp.Diagnostics)
}

func objectField(out any, name string) any {
	obj, _ := out.(map[string]any)
	return obj[name]
}

type allocationSource struct {
	path string
	name string
}

// allocation is the endpoint a planned allocate_from creates the object
// through, with the allocation's options added to the payload.
func (r *genericResource) allocation(plan map[string]attr.Value, payload map[string]any) (allocationSource, bool) {
	a := r.model.AllocateFrom
	if a == nil {
		return allocationSource{}, false
	}
	obj, ok := plan["allocate_from"].(types.Object)
	if !ok || !known(obj) {
		return allocationSource{}, false
	}
	attrs := obj.Attributes()
	for _, s := range a.Sources {
		id, ok := attrs[s.Attr].(types.Int64)
		if !ok || !known(id) {
			continue
		}
		for _, o := range a.Options {
			if n, ok := attrs[o.Attr].(types.Int64); ok && known(n) {
				payload[o.Attr] = n.ValueInt64()
			}
		}
		target := s.Target
		if t := r.doc.Models[s.Target]; t != nil {
			target = "netbox_" + t.TypeName
		}
		return allocationSource{
			path: strings.Replace(s.Path, "{id}", strconv.FormatInt(id.ValueInt64(), 10), 1),
			name: fmt.Sprintf("%s %d", target, id.ValueInt64()),
		}, true
	}
	return allocationSource{}, false
}

func (r *genericResource) Read(ctx context.Context, req resource.ReadRequest, resp *resource.ReadResponse) {
	var state types.Object
	resp.Diagnostics.Append(req.State.Get(ctx, &state)...)
	if resp.Diagnostics.HasError() {
		return
	}
	prior := state.Attributes()
	id, ok := prior["id"].(types.Int64)
	if !ok || !known(id) {
		var ident identityModel
		if req.Identity != nil {
			resp.Diagnostics.Append(req.Identity.Get(ctx, &ident)...)
		}
		id = ident.ID
	}
	if !known(id) {
		resp.Diagnostics.AddError("Reading "+r.model.TypeName, "state has no id")
		return
	}
	out, err := r.data.client.Do(ctx, "GET", r.itemPath(id.ValueInt64()), nil, nil)
	if client.IsNotFound(err) {
		resp.State.RemoveResource(ctx)
		return
	}
	if err != nil {
		resp.Diagnostics.AddError("Reading "+r.model.TypeName, err.Error())
		return
	}
	hidden, diags := loadWritingOnly(ctx, req.Private)
	resp.Diagnostics.Append(diags...)
	r.store(ctx, out, prior, hidden, false, &resp.State, resp.Identity, &resp.Diagnostics)
}

func (r *genericResource) Update(ctx context.Context, req resource.UpdateRequest, resp *resource.UpdateResponse) {
	plan, cfg, diags := r.planAndConfig(ctx, req.Plan.Get, req.Config.Get)
	resp.Diagnostics.Append(diags...)
	var state types.Object
	resp.Diagnostics.Append(req.State.Get(ctx, &state)...)
	if resp.Diagnostics.HasError() {
		return
	}
	prior := state.Attributes()
	payload, diags := r.payload(plan, prior, cfg)
	resp.Diagnostics.Append(diags...)
	files, diags := r.uploads(plan, prior, cfg)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}
	id, ok := idOf(prior)
	if !ok {
		resp.Diagnostics.AddError("Updating "+r.model.TypeName, "state has no id")
		return
	}

	var (
		out any
		err error
	)
	if len(payload) > 0 {
		out, err = r.data.client.Do(ctx, "PATCH", r.itemPath(id), nil, payload)
	}
	if err == nil && len(files) > 0 {
		out, err = r.data.client.DoMultipart(ctx, "PATCH", r.itemPath(id), nil, files)
	}
	if err == nil && out == nil {
		out, err = r.data.client.Do(ctx, "GET", r.itemPath(id), nil, nil)
	}
	if err != nil {
		resp.Diagnostics.AddError("Updating "+r.model.TypeName, err.Error())
		return
	}
	plan["id"] = prior["id"]
	hidden := writingOnly(r.model, cfg)
	resp.Diagnostics.Append(saveWritingOnly(ctx, r.model, resp.Private, hidden)...)
	r.store(ctx, out, plan, hidden, true, &resp.State, resp.Identity, &resp.Diagnostics)
}

func (r *genericResource) Delete(ctx context.Context, req resource.DeleteRequest, resp *resource.DeleteResponse) {
	var state types.Object
	resp.Diagnostics.Append(req.State.Get(ctx, &state)...)
	if resp.Diagnostics.HasError() {
		return
	}
	id, ok := idOf(state.Attributes())
	if !ok {
		return
	}
	_, err := r.data.client.Do(ctx, "DELETE", r.itemPath(id), nil, nil)
	if err != nil && !client.IsNotFound(err) {
		resp.Diagnostics.AddError("Deleting "+r.model.TypeName, err.Error())
	}
}

func (r *genericResource) ImportState(ctx context.Context, req resource.ImportStateRequest, resp *resource.ImportStateResponse) {
	if req.ID != "" {
		id, err := strconv.ParseInt(req.ID, 10, 64)
		if err != nil {
			resp.Diagnostics.AddError("Invalid import ID", fmt.Sprintf("expected NetBox's numeric ID, got %q", req.ID))
			return
		}
		resp.Diagnostics.Append(resp.State.SetAttribute(ctx, path.Root("id"), types.Int64Value(id))...)
		return
	}
	var ident identityModel
	resp.Diagnostics.Append(req.Identity.Get(ctx, &ident)...)
	if resp.Diagnostics.HasError() {
		return
	}
	resp.Diagnostics.Append(resp.State.SetAttribute(ctx, path.Root("id"), ident.ID)...)
}

type getter func(context.Context, any) diag.Diagnostics

func (r *genericResource) planAndConfig(ctx context.Context, plan, cfg getter) (map[string]attr.Value, map[string]attr.Value, diag.Diagnostics) {
	var p, c types.Object
	var diags diag.Diagnostics
	diags.Append(plan(ctx, &p)...)
	diags.Append(cfg(ctx, &c)...)
	if diags.HasError() {
		return nil, nil, diags
	}
	return p.Attributes(), c.Attributes(), diags
}

// payload builds the write body. On create it carries every known value; on
// update only what changed, so attributes Terraform does not manage are left
// alone. Write-only values come from configuration, since plans never hold them.
func (r *genericResource) payload(plan, state, cfg map[string]attr.Value) (map[string]any, diag.Diagnostics) {
	var diags diag.Diagnostics
	body := map[string]any{}
	target := r.data.target
	for _, f := range r.model.Ordered {
		if !f.Writable() || !f.PresentIn(target) {
			continue
		}
		if f.Kind == "file" {
			// Files go as uploads; only clearing one goes in the JSON body.
			if isUpload(f) && state != nil && isNull(plan[f.Attr]) && !isNull(state[f.Attr]) {
				if clearing, ok := clearValue(f, target); ok {
					body[f.API] = clearing
				}
			}
			continue
		}
		if hasWriteOnlyForm(f) && (f.WriteOnly || !isNull(cfg[woAttr(f)])) {
			if v, send := secretToSend(f, plan, state, cfg); send {
				if j, err := toJSON(f, v); err == nil {
					body[f.API] = j
				}
			}
			continue
		}
		if f.WriteOnly {
			// An instruction such as Module.adopt_components acts on the
			// create; repeating it on update would mean something else.
			if f.Instruction() && state != nil {
				continue
			}
			if v := cfg[f.Attr]; known(v) {
				if j, err := toJSON(f, v); err == nil {
					body[f.API] = j
				}
			}
			continue
		}
		if f.Kind == "tag_names" && len(r.data.defaultTags) > 0 {
			if j, send := r.withDefaultTags(f, plan, state); send {
				body[f.API] = j
			}
			continue
		}
		v := plan[f.Attr]
		if v == nil || v.IsUnknown() {
			continue
		}
		if state == nil {
			if v.IsNull() {
				continue
			}
		} else if prior := state[f.Attr]; prior != nil && v.Equal(prior) {
			continue
		}
		if v.IsNull() {
			if prior := state[f.Attr]; prior == nil || prior.IsNull() {
				continue
			}
			clearing, ok := clearValue(f, target)
			if !ok {
				diags.AddAttributeError(path.Root(f.Attr), "NetBox cannot clear this value",
					fmt.Sprintf("NetBox %s offers no way to remove %s once set; give it a value instead.", target, f.Attr))
				continue
			}
			body[f.API] = clearing
			continue
		}
		j, err := toJSON(f, v)
		if err != nil {
			diags.AddAttributeError(path.Root(f.Attr), "Invalid value", err.Error())
			continue
		}
		body[f.API] = j
	}
	return body, diags
}

// withDefaultTags is the tags body when the provider has default tags: the
// configured names plus the defaults, sent on create and whenever the
// configured names change.
func (r *genericResource) withDefaultTags(f *ir.Field, plan, state map[string]attr.Value) (any, bool) {
	v := plan[f.Attr]
	if v != nil && v.IsUnknown() {
		return nil, false
	}
	if state != nil {
		if prior := state[f.Attr]; prior != nil && v != nil && v.Equal(prior) {
			return nil, false
		}
	}
	names := map[string]bool{}
	for _, n := range r.data.defaultTags {
		names[n] = true
	}
	for _, n := range setStrings(v) {
		names[n] = true
	}
	return tagObjects(slices.Sorted(maps.Keys(names))), true
}

// hideDefaultTags leaves the provider's default tags out of a resource's
// tags, unless its configuration lists them as well.
func hideDefaultTags(v, prior attr.Value, defaults []string) attr.Value {
	set, ok := v.(types.Set)
	if !ok || !known(set) {
		return v
	}
	keep := map[string]bool{}
	for _, n := range setStrings(prior) {
		keep[n] = true
	}
	hidden := map[string]bool{}
	for _, n := range defaults {
		hidden[n] = !keep[n]
	}
	var elems []attr.Value
	for _, e := range set.Elements() {
		if s, ok := e.(types.String); ok && hidden[s.ValueString()] {
			continue
		}
		elems = append(elems, e)
	}
	if len(elems) == 0 && !known(prior) {
		return types.SetNull(types.StringType)
	}
	out, diags := types.SetValue(types.StringType, elems)
	if diags.HasError() {
		return v
	}
	return out
}

// setStrings is the members of a known set of strings, or nothing.
func setStrings(v attr.Value) []string {
	set, ok := v.(types.Set)
	if !ok || !known(set) {
		return nil
	}
	var out []string
	for _, e := range set.Elements() {
		if s, ok := e.(types.String); ok && known(s) {
			out = append(out, s.ValueString())
		}
	}
	return out
}

// state converts a NetBox object to Terraform state relative to prior values,
// leaving out the readable secrets in hidden.
func (r *genericResource) state(out any, prior map[string]attr.Value, hidden map[string]bool) (map[string]attr.Value, int64, error) {
	obj, ok := out.(map[string]any)
	if !ok {
		return nil, 0, fmt.Errorf("NetBox returned %T, not an object", out)
	}
	id, err := asInt(obj["id"])
	if err != nil {
		return nil, 0, fmt.Errorf("NetBox returned no id: %w", err)
	}
	values := map[string]attr.Value{"id": types.Int64Value(id), "url": urlValue(obj)}
	for _, f := range r.model.Ordered {
		if f.WriteOnly {
			values[f.Attr] = nullOf(attrType(f))
			continue
		}
		if isUpload(f) {
			if err := uploadState(f, obj, prior, values); err != nil {
				return nil, 0, err
			}
			continue
		}
		if f.Kind == "polymorphic" {
			values[f.Attr] = polymorphicFromJSON(f, obj)
			continue
		}
		raw, present := obj[f.API]
		v, err := fromJSON(f, raw, present, prior[f.Attr])
		if err != nil {
			return nil, 0, err
		}
		if f.ResponseOnly && f.Secret && isNull(v) && known(prior[f.Attr]) {
			// A secret NetBox computes for one response, a token's plaintext,
			// reads back as null afterwards; the value is the first one.
			v = prior[f.Attr]
		}
		if f.Kind == "tag_names" && r.data != nil && len(r.data.defaultTags) > 0 {
			v = hideDefaultTags(v, prior[f.Attr], r.data.defaultTags)
		}
		values[f.Attr] = v
	}
	for _, f := range r.model.Ordered {
		secretState(f, values, prior, hidden)
	}
	if a := r.model.AllocateFrom; a != nil {
		// NetBox does not record how an object was allocated.
		v := prior["allocate_from"]
		if v == nil {
			v = types.ObjectNull(allocateFromType(a).AttrTypes)
		}
		values["allocate_from"] = v
	}
	return values, id, nil
}

type stateSetter interface {
	Set(context.Context, any) diag.Diagnostics
}

// store writes NetBox's object to state. After a write, it also reports any
// configured value NetBox replaced, where the data model says NetBox does
// that: a clearer account than Terraform's "inconsistent result after apply",
// and the state still records the object as it really is.
func (r *genericResource) store(ctx context.Context, out any, prior map[string]attr.Value, hidden map[string]bool, afterWrite bool, st stateSetter, ident *tfsdk.ResourceIdentity, diags *diag.Diagnostics) {
	values, id, err := r.state(out, prior, hidden)
	if err != nil {
		diags.AddError("Reading NetBox's response for "+r.model.TypeName, err.Error())
		return
	}
	if afterWrite {
		allocated := r.model.AllocateFrom != nil && !isNull(prior["allocate_from"])
		for _, f := range r.model.Ordered {
			planned := prior[f.Attr]
			inherited := allocated && r.model.AllocatorSets(f)
			if (!f.Overwritten() && !inherited) || !known(planned) || values[f.Attr].Equal(planned) {
				continue
			}
			because := replacedBecause(f)
			if inherited {
				because = "an allocated object takes it from its source"
			}
			diags.AddAttributeError(path.Root(f.Attr), "NetBox replaced this value",
				fmt.Sprintf("NetBox stored %s for %s instead of the configured %s, because %s. "+
					"Remove %s from the configuration, or set it to the value NetBox uses.",
					values[f.Attr], f.Attr, planned, because, f.Attr))
		}
	}
	obj, d := types.ObjectValue(r.otype.AttrTypes, values)
	diags.Append(d...)
	if diags.HasError() {
		return
	}
	diags.Append(st.Set(ctx, obj)...)
	if ident != nil {
		diags.Append(ident.Set(ctx, identityModel{ID: types.Int64Value(id)})...)
	}
}

// ModifyPlan gates the plan against the connected NetBox version (ADR-3), so
// a mismatch is a plan-time diagnostic naming the version rather than an
// apply-time 400.
func (r *genericResource) ModifyPlan(ctx context.Context, req resource.ModifyPlanRequest, resp *resource.ModifyPlanResponse) {
	if req.Plan.Raw.IsNull() || r.data == nil {
		// Destroy, or no provider configuration yet (terraform validate).
		return
	}
	target := r.data.target
	creating := req.State.Raw.IsNull()
	if creating && !r.model.ManagedOn(target) {
		resp.Diagnostics.AddError("Not writable on this NetBox",
			fmt.Sprintf("NetBox %s has no writable endpoint for %s.", target, r.model.TypeName))
		return
	}

	var plan, cfg types.Object
	resp.Diagnostics.Append(req.Plan.Get(ctx, &plan)...)
	resp.Diagnostics.Append(req.Config.Get(ctx, &cfg)...)
	if resp.Diagnostics.HasError() {
		return
	}
	planned, configured := plan.Attributes(), cfg.Attributes()
	var prior map[string]attr.Value
	if !creating {
		var state types.Object
		resp.Diagnostics.Append(req.State.Get(ctx, &state)...)
		if resp.Diagnostics.HasError() {
			return
		}
		prior = state.Attributes()
	}
	allocating := r.model.AllocateFrom != nil && !isNull(planned["allocate_from"])
	fresh := creating || r.replacing(planned, prior)
	noOp := !creating && sameValues(planned, prior)
	changed := r.planAllocation(planned, configured, prior, allocating, fresh)
	filesChanged, diags := r.planFiles(planned, configured, prior, fresh)
	resp.Diagnostics.Append(diags...)
	refilled := r.planRefills(planned, configured, prior, creating)
	changed = changed || filesChanged || refilled
	for name := range writingOnly(r.model, configured) {
		// The write-only alternative is in use, so the state stops holding
		// the secret, including one an import or an earlier apply stored.
		if pv := planned[name]; pv != nil && !pv.IsNull() {
			planned[name] = nullOf(pv.Type(ctx))
			changed = true
		}
	}
	if noOp && changed {
		// Terraform saw no change and kept every computed value. This plan
		// writes after all, so the values NetBox rewrites on a write, such as
		// last_updated, are unknown again.
		r.unknownAfterWrite(planned, configured)
	}

	for _, f := range r.model.Ordered {
		if !f.Writable() {
			continue
		}
		cv := configured[f.Attr]
		set := cv != nil && !cv.IsNull()
		at := path.Root(f.Attr)

		if !f.PresentIn(target) {
			if set {
				resp.Diagnostics.AddAttributeError(at, "Not available on this NetBox", availability(f, target))
			} else if pv := planned[f.Attr]; pv != nil && !pv.IsNull() {
				// A schema default for a field this NetBox does not have.
				planned[f.Attr] = nullOf(attrType(f))
				changed = true
			}
			continue
		}
		if creating && !set {
			if def, ok := createDefault(r.doc, r.model, f); ok {
				if v := defaultValue(def); v != nil && !v.Equal(planned[f.Attr]) {
					planned[f.Attr] = v
					changed = true
				}
			}
		}
		if set && !f.WritableOn(target) {
			resp.Diagnostics.AddAttributeError(at, "Read-only on this NetBox",
				fmt.Sprintf("%s is read-only on NetBox %s; it is writable from NetBox %s.", f.Attr, target, firstOf(f.WritableIn)))
			continue
		}
		if creating && f.RefusedUnsetOn(target) && leftUnset(cv) && !r.configuresAny(configured, f.WhenSent()) {
			detail := fmt.Sprintf("NetBox %s refuses a %s without %s.", target, r.model.TypeName, f.Attr)
			if sent := r.attrNames(f.WhenSent()); len(sent) > 0 {
				detail += fmt.Sprintf(" Set it, or set %s for NetBox to fill it.", strings.Join(sent, " and "))
			}
			resp.Diagnostics.AddAttributeError(at, "Required on this NetBox", detail)
		}
		if creating && f.RequiredOn(target) && !set && !f.WriteOnly {
			if pv := planned[f.Attr]; pv == nil || pv.IsNull() {
				detail := fmt.Sprintf("NetBox %s requires %s.", target, f.Attr)
				if r.model.AllocatorSets(f) {
					detail = fmt.Sprintf("NetBox %s requires %s; set it, or allocate_from to have NetBox choose.", target, f.Attr)
				}
				resp.Diagnostics.AddAttributeError(at, "Required on this NetBox", detail)
			}
		}
		if set && f.Enum != nil && f.Enum.Exhaustive && len(f.Enum.ValuesIn) > 0 && known(cv) {
			if s, err := asString(enumValue(cv)); err == nil {
				if versions, gated := f.Enum.ValuesIn[s]; gated && !contains(versions, target.String()) {
					resp.Diagnostics.AddAttributeError(at, "Value not available on this NetBox",
						fmt.Sprintf("%q is not a valid %s on NetBox %s.", s, f.Attr, target))
				}
			}
		}
	}

	if changed && !resp.Diagnostics.HasError() {
		obj, d := types.ObjectValue(r.otype.AttrTypes, planned)
		resp.Diagnostics.Append(d...)
		if !resp.Diagnostics.HasError() {
			resp.Diagnostics.Append(resp.Plan.Set(ctx, obj)...)
		}
	}
}

// planAllocation plans the fields an allocation chooses or inherits. While
// allocating they are NetBox's to fill: unknown until the object exists, then
// kept. Otherwise they behave as plain fields, unset meaning empty.
func (r *genericResource) planAllocation(planned, configured, prior map[string]attr.Value, allocating, fresh bool) bool {
	if r.model.AllocateFrom == nil {
		return false
	}
	changed := false
	for _, f := range r.model.Ordered {
		if !r.model.AllocatorSets(f) || !isNull(configured[f.Attr]) {
			continue
		}
		var v attr.Value
		switch {
		case allocating && fresh:
			v = unknownOf(attrType(f))
		case allocating:
			v = prior[f.Attr]
		default:
			if md, _ := baseMode(r.doc, f); md != modeOptional && md != modeRequired {
				continue
			}
			v = nullOf(attrType(f))
		}
		if v != nil && !v.Equal(planned[f.Attr]) {
			planned[f.Attr] = v
			changed = true
		}
	}
	return changed
}

// planRefills marks unknown a value NetBox fills again whenever a field it is
// filled from is written, such as port_mappings from ports and protocol, when
// the plan changes one of those fields; otherwise the state's value stands.
func (r *genericResource) planRefills(planned, configured, prior map[string]attr.Value, creating bool) bool {
	if creating {
		return false
	}
	changed := false
	for _, f := range r.model.Ordered {
		if !isNull(configured[f.Attr]) {
			continue
		}
		for _, name := range f.WhenSent() {
			src := r.model.FieldByName(name)
			if src == nil {
				continue
			}
			if pv := planned[src.Attr]; pv != nil && !pv.Equal(prior[src.Attr]) {
				planned[f.Attr] = unknownOf(attrType(f))
				changed = true
				break
			}
		}
	}
	return changed
}

// leftUnset reports whether a configured value leaves a field empty: null,
// or a known empty list or set. An unknown value may yet be set.
func leftUnset(v attr.Value) bool {
	if v == nil || v.IsNull() {
		return true
	}
	if v.IsUnknown() {
		return false
	}
	switch x := v.(type) {
	case types.List:
		return len(x.Elements()) == 0
	case types.Set:
		return len(x.Elements()) == 0
	}
	return false
}

// configuresAny reports whether the configuration sets any of the fields,
// given by data-model name.
func (r *genericResource) configuresAny(configured map[string]attr.Value, names []string) bool {
	for _, name := range names {
		if f := r.model.FieldByName(name); f != nil && !isNull(configured[f.Attr]) {
			return true
		}
	}
	return false
}

// attrNames are the attributes of fields given by data-model name.
func (r *genericResource) attrNames(names []string) []string {
	var out []string
	for _, name := range names {
		if f := r.model.FieldByName(name); f != nil {
			out = append(out, f.Attr)
		}
	}
	return out
}

// sameValues reports whether a plan matches the prior state attribute by
// attribute.
func sameValues(planned, prior map[string]attr.Value) bool {
	if prior == nil || len(planned) != len(prior) {
		return false
	}
	for name, v := range planned {
		if p, ok := prior[name]; !ok || !v.Equal(p) {
			return false
		}
	}
	return true
}

// unknownAfterWrite marks unknown the computed values a write can change:
// those the schema does not keep from state.
func (r *genericResource) unknownAfterWrite(planned, configured map[string]attr.Value) {
	for _, f := range r.model.Ordered {
		md, _ := fieldMode(r.doc, r.model, f)
		computed := md == modeComputed || (md == modeOptionalComputed && isNull(configured[f.Attr]))
		if computed && !keepsState(md, f) && f.Kind != "file" {
			planned[f.Attr] = unknownOf(attrType(f))
		}
	}
}

// replacing reports whether the plan replaces the object, by the same rules
// the attributes' RequiresReplace modifiers follow; the resource-level plan
// does not see their verdict.
func (r *genericResource) replacing(planned, prior map[string]attr.Value) bool {
	if prior == nil {
		return false
	}
	for _, f := range r.model.Ordered {
		if fixedAtCreate(r.model, f) && f.Writable() {
			if pv := planned[f.Attr]; pv != nil && !pv.Equal(prior[f.Attr]) {
				return true
			}
			if hasWriteOnlyForm(f) {
				if pv := planned[woVersionAttr(f)]; !isNull(pv) && !pv.Equal(prior[woVersionAttr(f)]) {
					return true
				}
			}
		}
	}
	if r.model.AllocateFrom != nil {
		pv, sv := planned["allocate_from"], prior["allocate_from"]
		return !isNull(pv) && !isNull(sv) && !pv.Equal(sv)
	}
	return false
}

// ValidateConfig rejects setting a value and asking NetBox to allocate it,
// and one half of a generic foreign key without the other.
func (r *genericResource) ValidateConfig(ctx context.Context, req resource.ValidateConfigRequest, resp *resource.ValidateConfigResponse) {
	var cfg types.Object
	resp.Diagnostics.Append(req.Config.Get(ctx, &cfg)...)
	if resp.Diagnostics.HasError() {
		return
	}
	configured := cfg.Attributes()
	for _, f := range r.model.Ordered {
		if other, ok := configured[f.SetWith]; ok && !isNull(configured[f.Attr]) && isNull(other) {
			resp.Diagnostics.AddAttributeError(path.Root(f.SetWith), "Missing configuration",
				fmt.Sprintf("NetBox takes %s only together with %s: set both, or neither.", f.Attr, f.SetWith))
		}
	}
	if a := r.model.AllocateFrom; a != nil && known(configured["allocate_from"]) && known(configured[a.Allocates]) {
		resp.Diagnostics.AddAttributeError(path.Root("allocate_from"), "Conflicting configuration",
			fmt.Sprintf("Set %s or allocate_from, not both.", a.Allocates))
	}
}

func availability(f *ir.Field, target ir.Version) string {
	if f.Until != "" {
		return fmt.Sprintf("%s was removed after NetBox %s; this NetBox is %s.", f.Attr, f.Until, target)
	}
	return fmt.Sprintf("%s requires NetBox %s or later; this NetBox is %s.", f.Attr, f.Since, target)
}

func enumValue(v attr.Value) any {
	switch x := v.(type) {
	case types.String:
		return x.ValueString()
	case types.Int64:
		return strconv.FormatInt(x.ValueInt64(), 10)
	}
	return nil
}

func replacedBecause(f *ir.Field) string {
	for _, s := range f.Supplied {
		if !s.Overwrites {
			continue
		}
		switch {
		case s.From != "":
			return "it copies " + s.From
		case len(s.WrittenBy) > 0:
			return "it recalculates it from " + strings.Join(s.WrittenBy, ", ")
		}
	}
	return "it sets the value itself"
}

func idOf(values map[string]attr.Value) (int64, bool) {
	id, ok := values["id"].(types.Int64)
	if !ok || !known(id) {
		return 0, false
	}
	return id.ValueInt64(), true
}

func firstOf(list []string) string {
	if len(list) == 0 {
		return "?"
	}
	return list[0]
}
