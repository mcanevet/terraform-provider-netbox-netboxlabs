package provider

import (
	"context"
	"fmt"
	"strconv"

	"github.com/hashicorp/terraform-plugin-framework/diag"
	"github.com/hashicorp/terraform-plugin-framework/list"
	listschema "github.com/hashicorp/terraform-plugin-framework/list/schema"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

var (
	_ list.ListResourceWithConfigure      = (*listResource)(nil)
	_ list.ListResourceWithValidateConfig = (*listResource)(nil)
)

// listResource finds a resource's objects for Terraform Search
// (`terraform query`), through the same list endpoint and filters as the
// model's list data source. Each result carries the resource's identity, so
// Terraform can generate import blocks and configuration for it.
type listResource struct {
	res *genericResource
}

func newListResource(doc *ir.IR, m *ir.Model) list.ListResource {
	return &listResource{res: genericResourceFor(doc, m)}
}

func (l *listResource) Metadata(ctx context.Context, req resource.MetadataRequest, resp *resource.MetadataResponse) {
	l.res.Metadata(ctx, req, resp)
}

func (l *listResource) ListResourceConfigSchema(_ context.Context, _ list.ListResourceSchemaRequest, resp *list.ListResourceSchemaResponse) {
	m := l.res.model
	resp.Schema = listschema.Schema{
		MarkdownDescription: fmt.Sprintf("Finds existing `netbox_%s` objects for Terraform Search, optionally filtered, "+
			"so they can be imported. Requires Terraform 1.14 or later.", m.TypeName),
		Attributes: map[string]listschema.Attribute{
			"filters": listschema.MapAttribute{
				ElementType:         types.ListType{ElemType: types.StringType},
				Optional:            true,
				MarkdownDescription: filtersDescription(m),
			},
		},
	}
}

func (l *listResource) Configure(_ context.Context, req resource.ConfigureRequest, resp *resource.ConfigureResponse) {
	if req.ProviderData == nil {
		return
	}
	data, ok := req.ProviderData.(*providerData)
	if !ok {
		resp.Diagnostics.AddError("Unexpected provider data", fmt.Sprintf("got %T", req.ProviderData))
		return
	}
	l.res.data = data
}

func (l *listResource) ValidateListResourceConfig(ctx context.Context, req list.ValidateConfigRequest, resp *list.ValidateConfigResponse) {
	var filters types.Map
	resp.Diagnostics.Append(req.Config.GetAttribute(ctx, path.Root("filters"), &filters)...)
	if !resp.Diagnostics.HasError() {
		resp.Diagnostics.Append(validateFilters(l.res.model, filters)...)
	}
}

func (l *listResource) List(ctx context.Context, req list.ListRequest, stream *list.ListResultsStream) {
	m := l.res.model
	var filters types.Map
	diags := req.Config.GetAttribute(ctx, path.Root("filters"), &filters)
	if l.res.data == nil {
		diags.AddError("Provider not configured", "The NetBox provider has no connection to search with.")
	}
	if diags.HasError() {
		stream.Results = list.ListResultsStreamDiagnostics(diags)
		return
	}
	query, d := filterQuery(m, filters, l.res.data.target)
	if diags.Append(d...); diags.HasError() {
		stream.Results = list.ListResultsStreamDiagnostics(diags)
		return
	}

	stream.Results = func(push func(list.ListResult) bool) {
		var found int64
		for offset := 0; ; {
			query.Set("limit", strconv.Itoa(pageSize))
			query.Set("offset", strconv.Itoa(offset))
			out, err := l.res.data.client.Do(ctx, "GET", m.Endpoint+"/", query, nil)
			if err != nil {
				var diags diag.Diagnostics
				diags.AddError("Searching "+m.TypeName, err.Error())
				push(list.ListResult{Diagnostics: diags})
				return
			}
			page, _ := out.(map[string]any)
			items, _ := page["results"].([]any)
			for _, item := range items {
				if req.Limit > 0 && found >= req.Limit {
					return
				}
				if !push(l.result(ctx, req, item)) {
					return
				}
				found++
			}
			if len(items) == 0 || page["next"] == nil {
				return
			}
			offset += len(items)
		}
	}
}

// result is one found object: its identity, a name to show, and with
// include_resource its full state, as an import would read it.
func (l *listResource) result(ctx context.Context, req list.ListRequest, item any) list.ListResult {
	result := req.NewListResult(ctx)
	values, id, err := l.res.state(item, nil, nil)
	if err != nil {
		result.Diagnostics.AddError("Reading a search result", err.Error())
		return result
	}
	result.DisplayName = fmt.Sprintf("%s %d", l.res.model.TypeName, id)
	if display, ok := objectField(item, "display").(string); ok && display != "" {
		result.DisplayName = display
	}
	result.Diagnostics.Append(result.Identity.Set(ctx, identityModel{ID: types.Int64Value(id)})...)
	if req.IncludeResource {
		obj, d := types.ObjectValue(l.res.otype.AttrTypes, values)
		result.Diagnostics.Append(d...)
		if !d.HasError() {
			result.Diagnostics.Append(result.Resource.Set(ctx, obj)...)
		}
	}
	return result
}
