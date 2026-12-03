package provider

import (
	"context"
	"fmt"
	"strconv"

	"github.com/hashicorp/terraform-plugin-framework/diag"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	"github.com/hashicorp/terraform-plugin-framework/resource/identityschema"
	rschema "github.com/hashicorp/terraform-plugin-framework/resource/schema"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/int64planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/tfsdk"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/client"
	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

var (
	_ resource.ResourceWithConfigure   = (*attachmentResource)(nil)
	_ resource.ResourceWithImportState = (*attachmentResource)(nil)
	_ resource.ResourceWithIdentity    = (*attachmentResource)(nil)
	_ resource.ResourceWithModifyPlan  = (*attachmentResource)(nil)
)

// attachmentResource sets one reference on a parent object once both exist.
// Its ID is the parent's: there is one per parent and field.
type attachmentResource struct {
	doc    *ir.IR
	att    *ir.Attachment
	parent *ir.Model
	field  *ir.Field
	data   *providerData
}

func newAttachmentResource(doc *ir.IR, a *ir.Attachment) resource.Resource {
	m := doc.Models[a.Model]
	return &attachmentResource{doc: doc, att: a, parent: m, field: m.Fields[a.Field]}
}

func (r *attachmentResource) Metadata(_ context.Context, req resource.MetadataRequest, resp *resource.MetadataResponse) {
	resp.TypeName = req.ProviderTypeName + "_" + r.att.TypeName
}

func (r *attachmentResource) Schema(_ context.Context, _ resource.SchemaRequest, resp *resource.SchemaResponse) {
	target := r.field.Attr
	if t := r.doc.Models[r.field.TargetModel()]; t != nil {
		target = "netbox_" + t.TypeName
	}
	resp.Schema = rschema.Schema{
		MarkdownDescription: r.att.Description,
		Version:             schemaVersion,
		Attributes: map[string]rschema.Attribute{
			"id": rschema.Int64Attribute{
				Computed:            true,
				MarkdownDescription: fmt.Sprintf("The `netbox_%s`'s ID.", r.parent.TypeName),
				PlanModifiers:       []planmodifier.Int64{int64planmodifier.UseStateForUnknown()},
			},
			r.att.ParentAttr: rschema.Int64Attribute{
				Required:            true,
				MarkdownDescription: fmt.Sprintf("ID of the `netbox_%s` to set `%s` on.", r.parent.TypeName, r.field.Attr),
				PlanModifiers:       []planmodifier.Int64{int64planmodifier.RequiresReplace()},
			},
			r.field.Attr: rschema.Int64Attribute{
				Required:            true,
				MarkdownDescription: fmt.Sprintf("ID of the `%s` to set as `%s`.", target, r.field.Attr),
			},
		},
	}
}

func (r *attachmentResource) IdentitySchema(_ context.Context, _ resource.IdentitySchemaRequest, resp *resource.IdentitySchemaResponse) {
	resp.IdentitySchema = identityschema.Schema{
		Attributes: map[string]identityschema.Attribute{
			"id": identityschema.Int64Attribute{
				RequiredForImport: true,
				Description:       "The parent object's NetBox ID.",
			},
		},
	}
}

func (r *attachmentResource) Configure(_ context.Context, req resource.ConfigureRequest, resp *resource.ConfigureResponse) {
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

func (r *attachmentResource) itemPath(id int64) string {
	return fmt.Sprintf("%s/%d/", r.parent.Endpoint, id)
}

func (r *attachmentResource) ModifyPlan(_ context.Context, req resource.ModifyPlanRequest, resp *resource.ModifyPlanResponse) {
	if req.Plan.Raw.IsNull() || r.data == nil {
		return
	}
	if target := r.data.target; !r.field.PresentIn(target) || !r.field.WritableOn(target) {
		resp.Diagnostics.AddError("Not available on this NetBox", availability(r.field, target))
	}
}

func (r *attachmentResource) Create(ctx context.Context, req resource.CreateRequest, resp *resource.CreateResponse) {
	var parent, value types.Int64
	resp.Diagnostics.Append(req.Plan.GetAttribute(ctx, path.Root(r.att.ParentAttr), &parent)...)
	resp.Diagnostics.Append(req.Plan.GetAttribute(ctx, path.Root(r.field.Attr), &value)...)
	if resp.Diagnostics.HasError() {
		return
	}
	out, err := r.data.client.Do(ctx, "PATCH", r.itemPath(parent.ValueInt64()), nil, map[string]any{r.field.API: value.ValueInt64()})
	if err != nil {
		resp.Diagnostics.AddError("Setting "+r.field.Attr, err.Error())
		return
	}
	r.store(ctx, out, &resp.State, resp.Identity, &resp.Diagnostics)
}

func (r *attachmentResource) Read(ctx context.Context, req resource.ReadRequest, resp *resource.ReadResponse) {
	var id types.Int64
	resp.Diagnostics.Append(req.State.GetAttribute(ctx, path.Root("id"), &id)...)
	if !known(id) && req.Identity != nil {
		var ident identityModel
		resp.Diagnostics.Append(req.Identity.Get(ctx, &ident)...)
		id = ident.ID
	}
	if resp.Diagnostics.HasError() {
		return
	}
	if !known(id) {
		resp.Diagnostics.AddError("Reading "+r.att.TypeName, "state has no id")
		return
	}
	out, err := r.data.client.Do(ctx, "GET", r.itemPath(id.ValueInt64()), nil, nil)
	if client.IsNotFound(err) {
		resp.State.RemoveResource(ctx)
		return
	}
	if err != nil {
		resp.Diagnostics.AddError("Reading "+r.att.TypeName, err.Error())
		return
	}
	r.store(ctx, out, &resp.State, resp.Identity, &resp.Diagnostics)
}

func (r *attachmentResource) Update(ctx context.Context, req resource.UpdateRequest, resp *resource.UpdateResponse) {
	var id, value types.Int64
	resp.Diagnostics.Append(req.State.GetAttribute(ctx, path.Root("id"), &id)...)
	resp.Diagnostics.Append(req.Plan.GetAttribute(ctx, path.Root(r.field.Attr), &value)...)
	if resp.Diagnostics.HasError() {
		return
	}
	out, err := r.data.client.Do(ctx, "PATCH", r.itemPath(id.ValueInt64()), nil, map[string]any{r.field.API: value.ValueInt64()})
	if err != nil {
		resp.Diagnostics.AddError("Setting "+r.field.Attr, err.Error())
		return
	}
	r.store(ctx, out, &resp.State, resp.Identity, &resp.Diagnostics)
}

func (r *attachmentResource) Delete(ctx context.Context, req resource.DeleteRequest, resp *resource.DeleteResponse) {
	var id types.Int64
	resp.Diagnostics.Append(req.State.GetAttribute(ctx, path.Root("id"), &id)...)
	if resp.Diagnostics.HasError() || !known(id) {
		return
	}
	_, err := r.data.client.Do(ctx, "PATCH", r.itemPath(id.ValueInt64()), nil, map[string]any{r.field.API: nil})
	if err != nil && !client.IsNotFound(err) {
		resp.Diagnostics.AddError("Clearing "+r.field.Attr, err.Error())
	}
}

func (r *attachmentResource) ImportState(ctx context.Context, req resource.ImportStateRequest, resp *resource.ImportStateResponse) {
	var id types.Int64
	if req.ID != "" {
		n, err := strconv.ParseInt(req.ID, 10, 64)
		if err != nil {
			resp.Diagnostics.AddError("Invalid import ID", fmt.Sprintf("expected the %s's numeric NetBox ID, got %q", r.parent.TypeName, req.ID))
			return
		}
		id = types.Int64Value(n)
	} else {
		var ident identityModel
		resp.Diagnostics.Append(req.Identity.Get(ctx, &ident)...)
		id = ident.ID
	}
	resp.Diagnostics.Append(resp.State.SetAttribute(ctx, path.Root("id"), id)...)
}

// store records the parent's current value for the field. A value cleared or
// changed outside Terraform reads back as such, and the next plan sets it.
func (r *attachmentResource) store(ctx context.Context, out any, st *tfsdk.State, ident *tfsdk.ResourceIdentity, diags *diag.Diagnostics) {
	obj, ok := out.(map[string]any)
	if !ok {
		diags.AddError("Reading "+r.att.TypeName, fmt.Sprintf("NetBox returned %T, not an object", out))
		return
	}
	id, err := asInt(obj["id"])
	if err != nil {
		diags.AddError("Reading "+r.att.TypeName, "NetBox returned no id")
		return
	}
	value, err := fromJSON(r.field, obj[r.field.API], true, nil)
	if err != nil {
		diags.AddError("Reading "+r.att.TypeName, err.Error())
		return
	}
	diags.Append(st.SetAttribute(ctx, path.Root("id"), types.Int64Value(id))...)
	diags.Append(st.SetAttribute(ctx, path.Root(r.att.ParentAttr), types.Int64Value(id))...)
	diags.Append(st.SetAttribute(ctx, path.Root(r.field.Attr), value)...)
	if ident != nil {
		diags.Append(ident.Set(ctx, identityModel{ID: types.Int64Value(id)})...)
	}
}
