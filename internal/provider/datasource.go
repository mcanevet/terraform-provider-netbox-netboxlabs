package provider

import (
	"context"
	"fmt"
	"net/url"
	"strconv"
	"strings"

	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/datasource"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

var _ datasource.DataSourceWithConfigure = (*genericDataSource)(nil)

// genericDataSource reads one NetBox object, by ID or by natural key.
type genericDataSource struct {
	model *ir.Model
	data  *providerData
	otype types.ObjectType
}

func newGenericDataSource(m *ir.Model) datasource.DataSource {
	return &genericDataSource{model: m, otype: objectType(m, true)}
}

func (d *genericDataSource) Metadata(_ context.Context, req datasource.MetadataRequest, resp *datasource.MetadataResponse) {
	resp.TypeName = req.ProviderTypeName + "_" + d.model.TypeName
}

func (d *genericDataSource) Schema(_ context.Context, _ datasource.SchemaRequest, resp *datasource.SchemaResponse) {
	resp.Schema = dataSourceSchema(d.model)
}

func (d *genericDataSource) Configure(_ context.Context, req datasource.ConfigureRequest, resp *datasource.ConfigureResponse) {
	if req.ProviderData == nil {
		return
	}
	data, ok := req.ProviderData.(*providerData)
	if !ok {
		resp.Diagnostics.AddError("Unexpected provider data", fmt.Sprintf("got %T", req.ProviderData))
		return
	}
	d.data = data
}

func (d *genericDataSource) Read(ctx context.Context, req datasource.ReadRequest, resp *datasource.ReadResponse) {
	var cfg types.Object
	resp.Diagnostics.Append(req.Config.Get(ctx, &cfg)...)
	if resp.Diagnostics.HasError() {
		return
	}
	configured := cfg.Attributes()

	var out any
	if id, ok := configured["id"].(types.Int64); ok && known(id) {
		var err error
		out, err = d.data.client.Do(ctx, "GET", fmt.Sprintf("%s/%d/", d.model.Endpoint, id.ValueInt64()), nil, nil)
		if err != nil {
			resp.Diagnostics.AddError("Reading "+d.model.TypeName, err.Error())
			return
		}
	} else {
		query, used := d.filters(configured)
		if len(used) == 0 {
			resp.Diagnostics.AddError("Nothing to look up by",
				fmt.Sprintf("Set id, or one or more of: %s.", strings.Join(d.lookupAttrs(), ", ")))
			return
		}
		query.Set("limit", "2")
		page, err := d.data.client.Do(ctx, "GET", d.model.Endpoint+"/", query, nil)
		if err != nil {
			resp.Diagnostics.AddError("Looking up "+d.model.TypeName, err.Error())
			return
		}
		results, _ := page.(map[string]any)["results"].([]any)
		switch len(results) {
		case 0:
			resp.Diagnostics.AddError("No match", fmt.Sprintf("No %s matches %s.", d.model.TypeName, strings.Join(used, ", ")))
			return
		case 1:
			out = results[0]
		default:
			resp.Diagnostics.AddError("More than one match",
				fmt.Sprintf("More than one %s matches %s; add attributes to narrow it, or use id.", d.model.TypeName, strings.Join(used, ", ")))
			return
		}
	}

	values, err := dataSourceValues(d.model, out, configured)
	if err != nil {
		resp.Diagnostics.AddError("Reading "+d.model.TypeName, err.Error())
		return
	}
	state, diags := types.ObjectValue(d.otype.AttrTypes, values)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}
	resp.Diagnostics.Append(resp.State.Set(ctx, state)...)
}

// dataSourceValues converts a NetBox object to data source attributes.
func dataSourceValues(m *ir.Model, out any, configured map[string]attr.Value) (map[string]attr.Value, error) {
	obj, ok := out.(map[string]any)
	if !ok {
		return nil, fmt.Errorf("NetBox returned %T, not an object", out)
	}
	id, err := asInt(obj["id"])
	if err != nil {
		return nil, fmt.Errorf("NetBox returned no id")
	}
	values := map[string]attr.Value{"id": types.Int64Value(id), "url": urlValue(obj)}
	for _, f := range m.Ordered {
		if f.WriteOnly {
			continue
		}
		if f.Kind == "polymorphic" {
			values[f.Attr] = polymorphicFromJSON(f, obj)
			continue
		}
		raw, present := obj[f.API]
		v, err := fromJSON(f, raw, present, configured[f.Attr])
		if err != nil {
			return nil, err
		}
		values[f.Attr] = v
	}
	return values, nil
}

func (d *genericDataSource) lookupAttrs() []string {
	var out []string
	for _, f := range d.model.Ordered {
		if lookupField(d.model, f) {
			out = append(out, f.Attr)
		}
	}
	return out
}

// filters turns configured natural-key attributes into NetBox list filters.
// References filter by their `_id` variant, as NetBox's filtersets expect.
func (d *genericDataSource) filters(configured map[string]attr.Value) (url.Values, []string) {
	query := url.Values{}
	var used []string
	for _, f := range d.model.Ordered {
		if !lookupField(d.model, f) {
			continue
		}
		v := configured[f.Attr]
		if !known(v) {
			continue
		}
		name := lookupFilter(f)
		var value string
		switch x := v.(type) {
		case types.String:
			value = x.ValueString()
		case types.Int64:
			value = strconv.FormatInt(x.ValueInt64(), 10)
		case types.Bool:
			value = strconv.FormatBool(x.ValueBool())
		default:
			continue
		}
		query.Set(name, value)
		used = append(used, f.Attr)
	}
	return query, used
}
