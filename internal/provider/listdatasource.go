package provider

import (
	"context"
	"fmt"
	"net/url"
	"slices"
	"sort"
	"strconv"
	"strings"

	"github.com/hashicorp/terraform-plugin-framework-validators/int64validator"
	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/datasource"
	dschema "github.com/hashicorp/terraform-plugin-framework/datasource/schema"
	"github.com/hashicorp/terraform-plugin-framework/diag"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/schema/validator"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

var (
	_ datasource.DataSourceWithConfigure      = (*listDataSource)(nil)
	_ datasource.DataSourceWithValidateConfig = (*listDataSource)(nil)
)

// pageSize is NetBox's default MAX_PAGE_SIZE; a smaller server limit just
// means more pages.
var pageSize = 1000

// listDataSource reads every NetBox object of a model that matches filters.
type listDataSource struct {
	model *ir.Model
	data  *providerData
	otype types.ObjectType
}

func newListDataSource(m *ir.Model) datasource.DataSource {
	return &listDataSource{model: m, otype: objectType(m, true)}
}

func (d *listDataSource) Metadata(_ context.Context, req datasource.MetadataRequest, resp *datasource.MetadataResponse) {
	resp.TypeName = req.ProviderTypeName + "_" + d.model.ListName
}

func (d *listDataSource) Schema(_ context.Context, _ datasource.SchemaRequest, resp *datasource.SchemaResponse) {
	item := map[string]dschema.Attribute{
		"id":  dschema.Int64Attribute{Computed: true, MarkdownDescription: "NetBox's numeric ID for the object."},
		"url": dschema.StringAttribute{Computed: true, MarkdownDescription: urlDescription},
	}
	for _, f := range d.model.Ordered {
		if !f.WriteOnly {
			item[f.Attr] = dataSourceAttribute(f, false, f.Description)
		}
	}
	resp.Schema = dschema.Schema{
		MarkdownDescription: fmt.Sprintf("Lists the objects `netbox_%s` reads one of, optionally filtered.", d.model.TypeName),
		Attributes: map[string]dschema.Attribute{
			"filters": dschema.MapAttribute{
				ElementType:         types.ListType{ElemType: types.StringType},
				Optional:            true,
				MarkdownDescription: filtersDescription(d.model),
			},
			"limit": dschema.Int64Attribute{
				Optional:            true,
				Validators:          []validator.Int64{int64validator.AtLeast(1)},
				MarkdownDescription: "Return at most this many objects. Unset, every match is returned.",
			},
			"results": dschema.ListNestedAttribute{
				Computed:            true,
				MarkdownDescription: "The matching objects, in NetBox's order.",
				NestedObject:        dschema.NestedAttributeObject{Attributes: item},
			},
		},
	}
}

// ValidateConfig rejects a filter the list endpoint does not take on any
// supported NetBox; Read checks the connected version.
func (d *listDataSource) ValidateConfig(ctx context.Context, req datasource.ValidateConfigRequest, resp *datasource.ValidateConfigResponse) {
	var filters types.Map
	resp.Diagnostics.Append(req.Config.GetAttribute(ctx, path.Root("filters"), &filters)...)
	if !resp.Diagnostics.HasError() {
		resp.Diagnostics.Append(validateFilters(d.model, filters)...)
	}
}

// filterQuery turns a filters map into the list endpoint's query, refusing a
// filter the connected NetBox does not apply.
func filterQuery(m *ir.Model, filters types.Map, target ir.Version) (url.Values, diag.Diagnostics) {
	var diags diag.Diagnostics
	query := url.Values{}
	for name, v := range filters.Elements() {
		if summary, detail, ok := checkFilter(m, name, &target); !ok {
			diags.AddAttributeError(path.Root("filters").AtMapKey(name), summary, detail)
			continue
		}
		values, ok := v.(types.List)
		if !ok {
			continue
		}
		for _, e := range values.Elements() {
			if s, ok := e.(types.String); ok && known(s) {
				query.Add(name, s.ValueString())
			}
		}
	}
	return query, diags
}

// validateFilters rejects filters the list endpoint takes on no supported
// NetBox, before any NetBox is contacted.
func validateFilters(m *ir.Model, filters types.Map) diag.Diagnostics {
	var diags diag.Diagnostics
	if filters.IsNull() || filters.IsUnknown() {
		return diags
	}
	for name := range filters.Elements() {
		if summary, detail, ok := checkFilter(m, name, nil); !ok {
			diags.AddAttributeError(path.Root("filters").AtMapKey(name), summary, detail)
		}
	}
	return diags
}

// responseShaping are query parameters that change what NetBox returns rather
// than which objects, so the provider could not read the result.
var responseShaping = map[string]bool{"brief": true, "fields": true, "omit": true, "format": true}

// checkFilter decides whether a filters key is a parameter the model's list
// endpoint applies, on the given NetBox version or, with none, on any
// supported version.
func checkFilter(m *ir.Model, name string, target *ir.Version) (summary, detail string, ok bool) {
	switch {
	case name == "limit" || name == "offset":
		return "Reserved filter", "The provider pages through results itself; use the limit attribute to cap them.", false
	case responseShaping[name]:
		return "Not a filter", fmt.Sprintf("%s changes the shape of NetBox's response, which the provider reads in full.", name), false
	case name == "ordering" || m.Filters == nil:
		return "", "", true
	}
	f, found := m.FilterFor(name)
	if !found {
		if len(m.Filters) == 0 {
			return "Unknown filter", fmt.Sprintf("NetBox's %s list takes no filters.", m.TypeName), false
		}
		detail := fmt.Sprintf("NetBox's %s list does not filter by %q, so it would ignore it and match every object.", m.TypeName, name)
		if near := closest(name, filterParameters(m)); len(near) > 0 {
			detail += " Did you mean " + strings.Join(near, " or ") + "?"
		}
		return "Unknown filter", detail, false
	}
	if target != nil && !f.In(*target) {
		return "Filter not available on this NetBox",
			fmt.Sprintf("%q filters NetBox %s only; this NetBox is %s.", name, strings.Join(f.Versions, ", "), target), false
	}
	return "", "", true
}

// filterParameters is every parameter the model's filters read, lookups
// included.
func filterParameters(m *ir.Model) []string {
	var out []string
	for _, name := range m.FilterNames() {
		out = append(out, name)
		for _, lookup := range m.Filters[name].Lookups {
			out = append(out, name+"__"+lookup)
		}
	}
	return out
}

// closest is up to three candidates within a small edit distance of name.
func closest(name string, candidates []string) []string {
	limit := max(2, len(name)/4)
	type scored struct {
		s string
		d int
	}
	var near []scored
	for _, c := range candidates {
		if d := editDistance(name, c); d <= limit {
			near = append(near, scored{c, d})
		}
	}
	sort.Slice(near, func(i, j int) bool {
		if near[i].d != near[j].d {
			return near[i].d < near[j].d
		}
		return near[i].s < near[j].s
	})
	var out []string
	for i := 0; i < len(near) && i < 3; i++ {
		out = append(out, fmt.Sprintf("%q", near[i].s))
	}
	return out
}

func editDistance(a, b string) int {
	prev := make([]int, len(b)+1)
	for j := range prev {
		prev[j] = j
	}
	for i := 1; i <= len(a); i++ {
		cur := make([]int, len(b)+1)
		cur[0] = i
		for j := 1; j <= len(b); j++ {
			cost := 1
			if a[i-1] == b[j-1] {
				cost = 0
			}
			cur[j] = min(prev[j]+1, cur[j-1]+1, prev[j-1]+cost)
		}
		prev = cur
	}
	return prev[len(b)]
}

// filtersDescription documents the filters a list data source accepts.
func filtersDescription(m *ir.Model) string {
	if m.Filters == nil {
		return "NetBox REST API filters: each key a filter name and each value a list of values to match any of."
	}
	if len(m.Filters) == 0 {
		return "NetBox's list endpoint for this model takes no filters."
	}
	var b strings.Builder
	b.WriteString("NetBox REST API filters: each key a filter and each value a list of values to match any of. " +
		"A filter NetBox does not define is rejected, because NetBox would ignore it and match every object. ")
	names := m.FilterNames()
	quoted := make([]string, len(names))
	for i, n := range names {
		quoted[i] = "`" + n + "`"
	}
	fmt.Fprintf(&b, "Filters: %s.", strings.Join(quoted, ", "))
	if example := lookupExample(m); example != "" {
		fmt.Fprintf(&b, " Each also takes the lookups NetBox defines on it, such as `%s`.", example)
	}
	if m.FiltersExtensibleBy == "custom_fields" {
		b.WriteString(" Custom fields filter as `cf_<name>`.")
	}
	b.WriteString(" `ordering` sorts the results by a field, prefixed with `-` to reverse.")
	return b.String()
}

func lookupExample(m *ir.Model) string {
	if f, ok := m.Filters["name"]; ok && slices.Contains(f.Lookups, "ic") {
		return "name__ic"
	}
	for _, name := range m.FilterNames() {
		if lookups := m.Filters[name].Lookups; len(lookups) > 0 {
			return name + "__" + lookups[0]
		}
	}
	return ""
}

func (d *listDataSource) Configure(_ context.Context, req datasource.ConfigureRequest, resp *datasource.ConfigureResponse) {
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

func (d *listDataSource) Read(ctx context.Context, req datasource.ReadRequest, resp *datasource.ReadResponse) {
	var filters types.Map
	var limit types.Int64
	resp.Diagnostics.Append(req.Config.GetAttribute(ctx, path.Root("filters"), &filters)...)
	resp.Diagnostics.Append(req.Config.GetAttribute(ctx, path.Root("limit"), &limit)...)
	if resp.Diagnostics.HasError() {
		return
	}

	query, diags := filterQuery(d.model, filters, d.data.target)
	resp.Diagnostics.Append(diags...)
	want := int64(-1)
	if known(limit) {
		want = limit.ValueInt64()
	}
	if resp.Diagnostics.HasError() {
		return
	}

	results := []attr.Value{}
	for offset := 0; want < 0 || int64(len(results)) < want; {
		size := int64(pageSize)
		if want >= 0 && want-int64(len(results)) < size {
			size = want - int64(len(results))
		}
		query.Set("limit", strconv.FormatInt(size, 10))
		query.Set("offset", strconv.Itoa(offset))
		out, err := d.data.client.Do(ctx, "GET", d.model.Endpoint+"/", query, nil)
		if err != nil {
			resp.Diagnostics.AddError("Listing "+d.model.ListName, err.Error())
			return
		}
		page, _ := out.(map[string]any)
		items, _ := page["results"].([]any)
		for _, item := range items {
			values, err := dataSourceValues(d.model, item, nil)
			if err != nil {
				resp.Diagnostics.AddError("Listing "+d.model.ListName, err.Error())
				return
			}
			obj, diags := types.ObjectValue(d.otype.AttrTypes, values)
			resp.Diagnostics.Append(diags...)
			if resp.Diagnostics.HasError() {
				return
			}
			results = append(results, obj)
		}
		if len(items) == 0 || page["next"] == nil {
			break
		}
		offset += len(items)
	}

	list, diags := types.ListValue(d.otype, results)
	resp.Diagnostics.Append(diags...)
	resp.Diagnostics.Append(resp.State.SetAttribute(ctx, path.Root("filters"), filters)...)
	resp.Diagnostics.Append(resp.State.SetAttribute(ctx, path.Root("limit"), limit)...)
	resp.Diagnostics.Append(resp.State.SetAttribute(ctx, path.Root("results"), list)...)
}
