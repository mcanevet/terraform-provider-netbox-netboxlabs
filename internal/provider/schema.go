package provider

import (
	"context"
	"fmt"
	"regexp"
	"strings"

	"github.com/hashicorp/terraform-plugin-framework-jsontypes/jsontypes"
	"github.com/hashicorp/terraform-plugin-framework-validators/float64validator"
	"github.com/hashicorp/terraform-plugin-framework-validators/int64validator"
	"github.com/hashicorp/terraform-plugin-framework-validators/stringvalidator"
	"github.com/hashicorp/terraform-plugin-framework/attr"
	dschema "github.com/hashicorp/terraform-plugin-framework/datasource/schema"
	"github.com/hashicorp/terraform-plugin-framework/path"
	rschema "github.com/hashicorp/terraform-plugin-framework/resource/schema"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/booldefault"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/boolplanmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/float64default"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/float64planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/int64default"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/int64planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/listplanmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/objectplanmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/setplanmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/stringdefault"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/stringplanmodifier"
	"github.com/hashicorp/terraform-plugin-framework/schema/validator"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

type mode int

const (
	modeComputed         mode = iota // read-only in every version
	modeRequired                     // required wherever the field exists
	modeOptional                     // unset means empty; NetBox's empty reads back as null
	modeOptionalComputed             // NetBox may fill it in, so state follows NetBox
	modeOptionalDefault              // a static default the plan can show
	modeWriteOnly                    // sent, never stored
)

// fieldMode decides how a field behaves in the union schema. A field another
// resource sets, or an allocation chooses, follows NetBox; ModifyPlan restores
// the plain behaviour when no allocation is involved.
func fieldMode(doc *ir.IR, m *ir.Model, f *ir.Field) (mode, any) {
	md, def := baseMode(doc, f)
	switch md {
	case modeRequired, modeOptional, modeOptionalDefault:
		if f.AttachedBy != "" || m.AllocatorSets(f) {
			return modeOptionalComputed, nil
		}
	}
	if _, ok := createDefault(doc, m, f); ok {
		return modeOptionalComputed, nil
	}
	return md, def
}

// createDefault is the static default of a field NetBox fixes at creation.
// The schema leaves it out, so that an existing object keeps the value it was
// created with, such as an imported token's version, and ModifyPlan plans it
// for a new object.
func createDefault(doc *ir.IR, m *ir.Model, f *ir.Field) (any, bool) {
	md, def := baseMode(doc, f)
	if md != modeOptionalDefault || !fixedAtCreate(m, f) || f.AttachedBy != "" || m.AllocatorSets(f) {
		return nil, false
	}
	return def, true
}

// fixedAtCreate reports whether NetBox refuses or ignores a change to the
// field after create, so that a change is a new object.
func fixedAtCreate(m *ir.Model, f *ir.Field) bool {
	return contains(m.Immutable, f.Name) || f.ReadOnlyOnUpdate
}

// baseMode is a field's behaviour from the data model alone. A field that is
// required on some versions only cannot be Required here; plan-time gating
// enforces it for the connected NetBox instead.
func baseMode(doc *ir.IR, f *ir.Field) (mode, any) {
	first := doc.NetBoxVersions[0]
	switch {
	case !f.Writable():
		return modeComputed, nil
	case f.WriteOnly:
		return modeWriteOnly, nil
	case f.Required && len(f.RequiredIn) == 0 && f.Since == first && f.Until == "" && len(f.WritableIn) == 0:
		return modeRequired, nil
	case len(f.WritableIn) > 0 || f.DefaultFromConfig || f.ServerFilled:
		// Read-only on some versions, defaulted from NetBox's configuration, or
		// filled in by NetBox when unset: in each case NetBox can hold a value
		// the configuration never set.
		return modeOptionalComputed, nil
	}
	if def, ok := staticDefault(f); ok {
		// A static default for a field some supported versions lack plans a
		// change on those versions that ModifyPlan can null but not undo: the
		// framework has already marked the resource's computed attributes
		// unknown. Leave the default to NetBox wherever the field exists.
		if f.Since != first || f.Until != "" {
			return modeOptionalComputed, nil
		}
		return modeOptionalDefault, def
	}
	if f.HasDefault && !isEmpty(f.Default) {
		return modeOptionalComputed, nil
	}
	return modeOptional, nil
}

func modelDescription(m *ir.Model) string {
	var b strings.Builder
	b.WriteString(m.Description)
	if !strings.HasSuffix(m.Description, ".") {
		b.WriteString(".")
	}
	if m.DocsURL != "" {
		fmt.Fprintf(&b, " See the [NetBox documentation](%s).", m.DocsURL)
	}
	if len(m.ManagedIn) > 0 {
		fmt.Fprintf(&b, " Writable on NetBox %s only.", strings.Join(m.ManagedIn, ", "))
	}
	return b.String()
}

func resourceSchema(doc *ir.IR, m *ir.Model) rschema.Schema {
	attrs := map[string]rschema.Attribute{
		"id": rschema.Int64Attribute{
			Computed:            true,
			MarkdownDescription: "NetBox's numeric ID for the object.",
			PlanModifiers:       []planmodifier.Int64{int64planmodifier.UseStateForUnknown()},
		},
		"url": rschema.StringAttribute{
			Computed:            true,
			MarkdownDescription: urlDescription,
			PlanModifiers:       []planmodifier.String{stringplanmodifier.UseStateForUnknown()},
		},
	}
	for _, f := range m.Ordered {
		attrs[f.Attr] = resourceAttribute(doc, m, f)
		for name, a := range secretAttributes(f, fixedAtCreate(m, f)) {
			attrs[name] = a
		}
		if isUpload(f) {
			attrs[urlAttr(f)] = rschema.StringAttribute{
				Computed:            true,
				MarkdownDescription: fmt.Sprintf("URL NetBox serves the uploaded `%s` from. NetBox may rename the file.", f.Attr),
				PlanModifiers:       []planmodifier.String{stringplanmodifier.UseStateForUnknown()},
			}
			attrs[shaAttr(f)] = rschema.StringAttribute{
				Computed: true,
				MarkdownDescription: fmt.Sprintf("SHA-256 of the local file at `%s`, read when planning, so that "+
					"changing the file's contents plans an upload.", f.Attr),
				PlanModifiers: []planmodifier.String{stringplanmodifier.UseStateForUnknown()},
			}
		}
	}
	if a := m.AllocateFrom; a != nil {
		attrs["allocate_from"] = allocateFromAttribute(a)
	}
	return rschema.Schema{MarkdownDescription: modelDescription(m), Attributes: attrs, Version: schemaVersion}
}

func allocateFromAttribute(a *ir.Allocator) rschema.Attribute {
	attrs := map[string]rschema.Attribute{}
	for _, s := range a.Sources {
		src := rschema.Int64Attribute{Required: len(a.Sources) == 1, Optional: len(a.Sources) > 1, MarkdownDescription: s.Description}
		if len(a.Sources) > 1 {
			var others []path.Expression
			for _, o := range a.Sources {
				if o != s {
					others = append(others, path.MatchRelative().AtParent().AtName(o.Attr))
				}
			}
			src.Validators = []validator.Int64{int64validator.ExactlyOneOf(others...)}
		}
		attrs[s.Attr] = src
	}
	for _, o := range a.Options {
		attrs[o.Attr] = rschema.Int64Attribute{Required: o.Required, Optional: !o.Required, MarkdownDescription: o.Description}
	}
	return rschema.SingleNestedAttribute{
		Optional:            true,
		MarkdownDescription: a.Description,
		Attributes:          attrs,
		PlanModifiers: []planmodifier.Object{objectplanmodifier.RequiresReplaceIf(
			reallocates,
			"Allocating from a different source replaces the object.",
			"Allocating from a different source replaces the object.",
		)},
	}
}

// reallocates replaces the object when an allocation's source changes. Adding
// allocate_from to an imported object, or removing it, leaves the object be.
func reallocates(_ context.Context, req planmodifier.ObjectRequest, resp *objectplanmodifier.RequiresReplaceIfFuncResponse) {
	resp.RequiresReplace = !req.StateValue.IsNull() && !req.PlanValue.IsNull() && !req.PlanValue.Equal(req.StateValue)
}

// allocateFromType is the object type of a model's allocate_from.
func allocateFromType(a *ir.Allocator) types.ObjectType {
	at := map[string]attr.Type{}
	for _, s := range a.Sources {
		at[s.Attr] = types.Int64Type
	}
	for _, o := range a.Options {
		at[o.Attr] = types.Int64Type
	}
	return types.ObjectType{AttrTypes: at}
}

func resourceAttribute(doc *ir.IR, m *ir.Model, f *ir.Field) rschema.Attribute {
	md, def := fieldMode(doc, m, f)
	required := md == modeRequired || (md == modeWriteOnly && f.Required && len(f.RequiredIn) == 0)
	optional := !required && md != modeComputed
	computed := md == modeComputed || md == modeOptionalComputed || md == modeOptionalDefault
	keepState := keepsState(md, f)
	replace := fixedAtCreate(m, f)
	desc := f.Description
	switch {
	case isUpload(f):
		desc += fmt.Sprintf(" Set it to the path of a local file to upload; NetBox's copy is at `%s`. "+
			"Removing it clears the file, if Terraform uploaded it.", urlAttr(f))
	case f.Kind == "file":
		desc += " Set it to the path of a local file to upload."
	}

	sensitive := f.Secret || (md == modeWriteOnly && !f.Instruction())
	switch t := attrType(f).(type) {
	case jsontypes.NormalizedType:
		a := rschema.StringAttribute{
			CustomType: t, Required: required, Optional: optional, Computed: computed,
			WriteOnly: md == modeWriteOnly, Sensitive: sensitive, MarkdownDescription: desc,
			PlanModifiers: stringModifiers(keepState, replace),
		}
		if hasWriteOnlyAlternative(f) {
			a.Validators = []validator.String{stringvalidator.ConflictsWith(path.MatchRoot(woAttr(f)))}
		}
		return a
	case types.ObjectType:
		mods := []planmodifier.Object{}
		if replace {
			mods = append(mods, objectplanmodifier.RequiresReplace())
		}
		return rschema.ObjectAttribute{
			AttributeTypes: t.AttrTypes, Computed: true, MarkdownDescription: desc, PlanModifiers: mods,
		}
	case types.SetType:
		mods := []planmodifier.Set{}
		if keepState {
			mods = append(mods, setplanmodifier.UseStateForUnknown())
		}
		if replace {
			mods = append(mods, setplanmodifier.RequiresReplace())
		}
		return rschema.SetAttribute{
			ElementType: t.ElemType, Required: required, Optional: optional, Computed: computed,
			MarkdownDescription: desc, PlanModifiers: mods,
		}
	case types.ListType:
		mods := []planmodifier.List{}
		if keepState {
			mods = append(mods, listplanmodifier.UseStateForUnknown())
		}
		if replace {
			mods = append(mods, listplanmodifier.RequiresReplace())
		}
		return rschema.ListAttribute{
			ElementType: t.ElemType, Required: required, Optional: optional, Computed: computed,
			MarkdownDescription: desc, PlanModifiers: mods,
		}
	}

	switch attrType(f) {
	case types.StringType:
		a := rschema.StringAttribute{
			Required: required, Optional: optional, Computed: computed,
			WriteOnly: md == modeWriteOnly, Sensitive: sensitive,
			MarkdownDescription: desc,
			PlanModifiers:       stringModifiers(keepState, replace),
			Validators:          stringValidators(m, f),
		}
		if s, ok := def.(string); ok {
			a.Default = stringdefault.StaticString(s)
		}
		return a
	case types.Int64Type:
		mods := []planmodifier.Int64{}
		if keepState {
			mods = append(mods, int64planmodifier.UseStateForUnknown())
		}
		if replace {
			mods = append(mods, int64planmodifier.RequiresReplace())
		}
		a := rschema.Int64Attribute{
			Required: required, Optional: optional, Computed: computed,
			MarkdownDescription: desc, PlanModifiers: mods, Validators: int64Validators(m, f),
		}
		if n, ok := def.(int64); ok {
			a.Default = int64default.StaticInt64(n)
		}
		return a
	case types.Float64Type:
		mods := []planmodifier.Float64{}
		if keepState {
			mods = append(mods, float64planmodifier.UseStateForUnknown())
		}
		if replace {
			mods = append(mods, float64planmodifier.RequiresReplace())
		}
		a := rschema.Float64Attribute{
			Required: required, Optional: optional, Computed: computed,
			MarkdownDescription: desc, PlanModifiers: mods, Validators: float64Validators(f),
		}
		if x, ok := def.(float64); ok {
			a.Default = float64default.StaticFloat64(x)
		}
		return a
	case types.BoolType:
		mods := []planmodifier.Bool{}
		if keepState {
			mods = append(mods, boolplanmodifier.UseStateForUnknown())
		}
		if replace {
			mods = append(mods, boolplanmodifier.RequiresReplace())
		}
		a := rschema.BoolAttribute{
			Required: required, Optional: optional, Computed: computed,
			WriteOnly: md == modeWriteOnly, MarkdownDescription: desc, PlanModifiers: mods,
		}
		if b, ok := def.(bool); ok {
			a.Default = booldefault.StaticBool(b)
		}
		return a
	}
	panic(fmt.Sprintf("%s.%s: no resource attribute for kind %q", m.Name, f.Name, f.Kind))
}

// keepsState decides whether an unknown computed value can be planned as its
// current one. Only values that cannot change under a later write qualify: a
// value NetBox copies from a related object, or derives from other objects,
// would be promised in the plan and then changed by NetBox.
func keepsState(md mode, f *ir.Field) bool {
	switch md {
	case modeComputed:
		// A response-only secret, a token's plaintext, is known only from
		// the create, so a later write must not plan it away.
		return f.API == "created" || (f.ResponseOnly && f.Secret)
	case modeOptionalComputed:
		switch {
		case len(f.Supplied) > 0:
			return f.SuppliedOnce()
		case f.APIOnly != nil:
			return false
		}
		return true
	}
	return false
}

func stringModifiers(keepState, replace bool) []planmodifier.String {
	mods := []planmodifier.String{}
	if keepState {
		mods = append(mods, stringplanmodifier.UseStateForUnknown())
	}
	if replace {
		mods = append(mods, stringplanmodifier.RequiresReplace())
	}
	return mods
}

// requiresPaths maps cleared_without (data-model names) to attribute paths:
// NetBox clears the field when these are unset, so setting it alone would be
// silently undone.
func requiresPaths(m *ir.Model, f *ir.Field) []path.Expression {
	var out []path.Expression
	for _, name := range f.ClearedWithout {
		if other := m.FieldByName(name); other != nil {
			out = append(out, path.MatchRoot(other.Attr))
		}
	}
	return out
}

func stringValidators(m *ir.Model, f *ir.Field) []validator.String {
	var out []validator.String
	v := f.Validators
	if v.MaxLength != nil {
		out = append(out, stringvalidator.LengthAtMost(int(*v.MaxLength)))
	}
	if v.MinLength != nil {
		out = append(out, stringvalidator.LengthAtLeast(int(*v.MinLength)))
	}
	for _, p := range v.Patterns {
		// The patterns are Python's; RE2 rejects a few constructs, and NetBox
		// still enforces those at apply.
		if re, err := regexp.Compile(p); err == nil {
			out = append(out, stringvalidator.RegexMatches(re, "must match "+p))
		}
	}
	for _, p := range v.ForbiddenPatterns {
		if re, err := regexp.Compile(p); err == nil {
			out = append(out, notMatching{re: re})
		}
	}
	if f.Kind == "enum" && f.Enum != nil && f.Enum.Exhaustive {
		values := make([]string, 0, len(f.Enum.Values))
		for _, x := range f.Enum.Values {
			if s, err := asString(x); err == nil {
				values = append(values, s)
			}
		}
		out = append(out, stringvalidator.OneOf(values...))
	}
	if paths := requiresPaths(m, f); len(paths) > 0 {
		out = append(out, stringvalidator.AlsoRequires(paths...))
	}
	if hasWriteOnlyAlternative(f) {
		out = append(out, stringvalidator.ConflictsWith(path.MatchRoot(woAttr(f))))
	}
	return out
}

func int64Validators(m *ir.Model, f *ir.Field) []validator.Int64 {
	var out []validator.Int64
	v := f.Validators
	if n, err := v.MinValue.Int64(); err == nil && v.MinValue != "" {
		out = append(out, int64validator.AtLeast(n))
	}
	if n, err := v.MaxValue.Int64(); err == nil && v.MaxValue != "" {
		out = append(out, int64validator.AtMost(n))
	}
	if len(v.Exclude) > 0 {
		var ex []int64
		for _, x := range v.Exclude {
			if n, err := asInt(x); err == nil {
				ex = append(ex, n)
			}
		}
		out = append(out, int64validator.NoneOf(ex...))
	}
	if f.Kind == "enum" && f.Enum != nil && f.Enum.Exhaustive {
		var values []int64
		for _, x := range f.Enum.Values {
			if n, err := asInt(x); err == nil {
				values = append(values, n)
			}
		}
		out = append(out, int64validator.OneOf(values...))
	}
	if paths := requiresPaths(m, f); len(paths) > 0 {
		out = append(out, int64validator.AlsoRequires(paths...))
	}
	return out
}

func float64Validators(f *ir.Field) []validator.Float64 {
	var out []validator.Float64
	v := f.Validators
	if x, err := v.MinValue.Float64(); err == nil && v.MinValue != "" {
		out = append(out, float64validator.AtLeast(x))
	}
	if x, err := v.MaxValue.Float64(); err == nil && v.MaxValue != "" {
		out = append(out, float64validator.AtMost(x))
	}
	return out
}

// lookupField reports whether a data source can be looked up by this field:
// a natural-key field, or one unique on its own, that NetBox's list endpoint
// filters by. A filter NetBox does not define would be ignored, and a lone
// object would match anything.
func lookupField(m *ir.Model, f *ir.Field) bool {
	if (!contains(m.NaturalKey, f.Name) && !contains(m.UniqueFields, f.Name)) || f.Secret || f.WriteOnly {
		return false
	}
	switch f.Kind {
	case "string", "int", "enum", "ref", "bool":
		_, filters := m.FilterFor(lookupFilter(f))
		return m.Filters == nil || filters
	}
	return false
}

// lookupFilter is the list filter for a lookup field: references filter by
// their `_id` variant, as NetBox's filtersets expect.
func lookupFilter(f *ir.Field) string {
	if f.Kind == "ref" {
		return f.API + "_id"
	}
	return f.API
}

func dataSourceSchema(m *ir.Model) dschema.Schema {
	attrs := map[string]dschema.Attribute{
		"id": dschema.Int64Attribute{
			Optional: true, Computed: true,
			MarkdownDescription: "NetBox's numeric ID for the object. Set this, or attributes that can look the object up, to choose it.",
		},
		"url": dschema.StringAttribute{Computed: true, MarkdownDescription: urlDescription},
	}
	for _, f := range m.Ordered {
		if f.WriteOnly {
			// NetBox never returns write-only values, so there is nothing to read.
			continue
		}
		lookup := lookupField(m, f)
		desc := f.Description
		if lookup {
			desc += " Can be used to look the object up."
		}
		attrs[f.Attr] = dataSourceAttribute(f, lookup, desc)
	}
	return dschema.Schema{MarkdownDescription: modelDescription(m), Attributes: attrs}
}

func dataSourceAttribute(f *ir.Field, lookup bool, desc string) dschema.Attribute {
	if f.Kind == "file" {
		desc += " The URL NetBox serves the file from."
	}
	switch t := attrType(f).(type) {
	case jsontypes.NormalizedType:
		return dschema.StringAttribute{CustomType: t, Computed: true, Sensitive: f.Secret, MarkdownDescription: desc}
	case types.ObjectType:
		return dschema.ObjectAttribute{AttributeTypes: t.AttrTypes, Computed: true, MarkdownDescription: desc}
	case types.SetType:
		return dschema.SetAttribute{ElementType: t.ElemType, Computed: true, MarkdownDescription: desc}
	case types.ListType:
		return dschema.ListAttribute{ElementType: t.ElemType, Computed: true, MarkdownDescription: desc}
	}
	switch attrType(f) {
	case types.StringType:
		return dschema.StringAttribute{Optional: lookup, Computed: true, Sensitive: f.Secret, MarkdownDescription: desc}
	case types.Int64Type:
		return dschema.Int64Attribute{Optional: lookup, Computed: true, MarkdownDescription: desc}
	case types.Float64Type:
		return dschema.Float64Attribute{Computed: true, MarkdownDescription: desc}
	case types.BoolType:
		return dschema.BoolAttribute{Optional: lookup, Computed: true, MarkdownDescription: desc}
	}
	panic(fmt.Sprintf("%s: no data source attribute for kind %q", f.Name, f.Kind))
}

const urlDescription = "The object's address in NetBox's REST API."

// urlValue is the object's API address from a NetBox response, which carries
// it on every object.
func urlValue(obj map[string]any) attr.Value {
	if s, ok := obj["url"].(string); ok && s != "" {
		return types.StringValue(s)
	}
	return types.StringNull()
}

// objectType is the Terraform object type of a whole resource or data source.
func objectType(m *ir.Model, dataSource bool) types.ObjectType {
	at := map[string]attr.Type{"id": types.Int64Type, "url": types.StringType}
	for _, f := range m.Ordered {
		if dataSource && f.WriteOnly {
			continue
		}
		at[f.Attr] = attrType(f)
		if isUpload(f) && !dataSource {
			at[urlAttr(f)] = types.StringType
			at[shaAttr(f)] = types.StringType
		}
		if !dataSource {
			secretTypes(f, at)
		}
	}
	if a := m.AllocateFrom; a != nil && !dataSource {
		at["allocate_from"] = allocateFromType(a)
	}
	return types.ObjectType{AttrTypes: at}
}

// notMatching rejects values matching a pattern, for NetBox's inverse_match
// regex validators.
type notMatching struct{ re *regexp.Regexp }

func (v notMatching) Description(context.Context) string { return "must not match " + v.re.String() }

func (v notMatching) MarkdownDescription(ctx context.Context) string { return v.Description(ctx) }

func (v notMatching) ValidateString(_ context.Context, req validator.StringRequest, resp *validator.StringResponse) {
	if req.ConfigValue.IsNull() || req.ConfigValue.IsUnknown() {
		return
	}
	if v.re.MatchString(req.ConfigValue.ValueString()) {
		resp.Diagnostics.AddAttributeError(req.Path, "Invalid value",
			fmt.Sprintf("%q must not match %s.", req.ConfigValue.ValueString(), v.re))
	}
}

func contains(list []string, v string) bool {
	for _, x := range list {
		if x == v {
			return true
		}
	}
	return false
}
