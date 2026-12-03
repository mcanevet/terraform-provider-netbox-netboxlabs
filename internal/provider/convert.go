package provider

import (
	"bytes"
	"encoding/json"
	"fmt"
	"net/netip"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/hashicorp/terraform-plugin-framework-jsontypes/jsontypes"
	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/types"
	"github.com/hashicorp/terraform-plugin-framework/types/basetypes"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

var polymorphicType = types.ObjectType{AttrTypes: map[string]attr.Type{
	"type": types.StringType,
	"id":   types.Int64Type,
}}

// attrType is the Terraform type for a field. The kind vocabulary is closed:
// compile_ir.py refuses to emit anything not handled here.
func attrType(f *ir.Field) attr.Type {
	switch f.Kind {
	case "string":
		return types.StringType
	case "enum":
		if f.Enum != nil && f.Enum.Base == "int" {
			return types.Int64Type
		}
		return types.StringType
	case "int", "ref":
		return types.Int64Type
	case "float":
		return types.Float64Type
	case "bool":
		return types.BoolType
	case "json":
		return jsontypes.NormalizedType{}
	case "ref_set":
		return types.SetType{ElemType: types.Int64Type}
	case "string_set", "tag_names":
		return types.SetType{ElemType: types.StringType}
	case "string_list":
		return types.ListType{ElemType: types.StringType}
	case "int_list":
		return types.ListType{ElemType: types.Int64Type}
	case "json_list":
		return types.ListType{ElemType: jsontypes.NormalizedType{}}
	case "string_list_list":
		return types.ListType{ElemType: types.ListType{ElemType: types.StringType}}
	case "int_list_list":
		return types.ListType{ElemType: types.ListType{ElemType: types.Int64Type}}
	case "polymorphic":
		return polymorphicType
	case "object_list":
		return types.ListType{ElemType: objectItemType(f)}
	case "file":
		// A local path. NetBox needs a multipart upload, which the provider
		// cannot send yet; COVERAGE.md lists the fields this affects.
		return types.StringType
	}
	panic(fmt.Sprintf("field %s: kind %q has no Terraform type", f.Name, f.Kind))
}

func objectItemType(f *ir.Field) types.ObjectType {
	at := make(map[string]attr.Type, len(f.Items))
	for name, it := range f.Items {
		at[name] = itemType(it)
	}
	return types.ObjectType{AttrTypes: at}
}

func itemType(it *ir.Item) attr.Type {
	switch it.Kind {
	case "int", "ref":
		return types.Int64Type
	case "float":
		return types.Float64Type
	case "bool":
		return types.BoolType
	case "enum":
		if it.Enum != nil && it.Enum.Base == "int" {
			return types.Int64Type
		}
	}
	return types.StringType
}

func nullOf(t attr.Type) attr.Value {
	switch tt := t.(type) {
	case jsontypes.NormalizedType:
		return jsontypes.NewNormalizedNull()
	case basetypes.StringType:
		return types.StringNull()
	case basetypes.Int64Type:
		return types.Int64Null()
	case basetypes.Float64Type:
		return types.Float64Null()
	case basetypes.BoolType:
		return types.BoolNull()
	case basetypes.SetType:
		return types.SetNull(tt.ElemType)
	case basetypes.ListType:
		return types.ListNull(tt.ElemType)
	case basetypes.ObjectType:
		return types.ObjectNull(tt.AttrTypes)
	}
	panic(fmt.Sprintf("no null value for %T", t))
}

func unknownOf(t attr.Type) attr.Value {
	switch tt := t.(type) {
	case jsontypes.NormalizedType:
		return jsontypes.NewNormalizedUnknown()
	case basetypes.StringType:
		return types.StringUnknown()
	case basetypes.Int64Type:
		return types.Int64Unknown()
	case basetypes.Float64Type:
		return types.Float64Unknown()
	case basetypes.BoolType:
		return types.BoolUnknown()
	case basetypes.SetType:
		return types.SetUnknown(tt.ElemType)
	case basetypes.ListType:
		return types.ListUnknown(tt.ElemType)
	case basetypes.ObjectType:
		return types.ObjectUnknown(tt.AttrTypes)
	}
	panic(fmt.Sprintf("no unknown value for %T", t))
}

func known(v attr.Value) bool { return v != nil && !v.IsNull() && !v.IsUnknown() }

func isNull(v attr.Value) bool { return v == nil || v.IsNull() }

// isEmpty reports whether NetBox's value is its representation of "unset":
// null, "", an empty list, or an object with nothing (or only nulls) in it.
// Custom fields come back as an object of every defined field, mostly null.
func isEmpty(raw any) bool {
	switch v := raw.(type) {
	case nil:
		return true
	case string:
		return v == ""
	case []any:
		return len(v) == 0
	case map[string]any:
		for _, x := range v {
			if x != nil {
				return false
			}
		}
		return true
	}
	return false
}

// fromJSON converts NetBox's value for a field to Terraform, relative to the
// prior value Terraform holds: the plan during create and update, state
// during refresh, nothing during import.
//
//   - A field NetBox did not return keeps the prior value. API-only flags
//     such as Module.adopt_components are accepted on write and never echoed.
//   - An empty NetBox value stays null when the prior was null, so a field the
//     configuration leaves unset does not appear set to "" or [].
//   - A value semantically equal to the prior keeps the prior's spelling, so
//     NetBox's normalisation (upper-cased MACs, compressed IPv6) is not drift.
func fromJSON(f *ir.Field, raw any, present bool, prior attr.Value) (attr.Value, error) {
	t := attrType(f)
	if !present {
		if known(prior) {
			return prior, nil
		}
		return nullOf(t), nil
	}
	if isEmpty(raw) && !known(prior) {
		return nullOf(t), nil
	}
	if f.Kind == "json" {
		return jsonFromAPI(raw, prior)
	}
	v, err := decode(f, t, raw)
	if err != nil {
		return nil, fmt.Errorf("%s: %w", f.API, err)
	}
	if known(prior) && semanticallyEqual(f, prior, v) {
		return prior, nil
	}
	return v, nil
}

func decode(f *ir.Field, t attr.Type, raw any) (attr.Value, error) {
	if raw == nil {
		return nullOf(t), nil
	}
	switch f.Kind {
	case "string":
		// Choice fields whose choices come from a registry rather than a fixed
		// enum (DataSource.type lists installed backends) are typed as strings
		// but still come back as {value, label}.
		s, err := asString(unwrapChoice(raw))
		if err != nil {
			return nil, err
		}
		return types.StringValue(s), nil
	case "enum":
		value := unwrapChoice(raw)
		if f.Enum != nil && f.Enum.Base == "int" {
			n, err := asInt(value)
			if err != nil {
				return nil, err
			}
			return types.Int64Value(n), nil
		}
		s, err := asString(value)
		if err != nil {
			return nil, err
		}
		return types.StringValue(s), nil
	case "int":
		n, err := asInt(unwrapChoice(raw))
		if err != nil {
			return nil, err
		}
		return types.Int64Value(n), nil
	case "ref":
		n, err := asInt(unwrapRef(raw))
		if err != nil {
			return nil, err
		}
		return types.Int64Value(n), nil
	case "float":
		x, err := asFloat(raw)
		if err != nil {
			return nil, err
		}
		return types.Float64Value(x), nil
	case "bool":
		b, ok := raw.(bool)
		if !ok {
			return nil, fmt.Errorf("expected a boolean, got %T", raw)
		}
		return types.BoolValue(b), nil
	case "ref_set", "string_set", "string_list", "int_list", "json_list", "string_list_list", "int_list_list", "tag_names":
		return decodeCollection(f.Kind, t, raw)
	case "object_list":
		return decodeObjects(f, raw)
	case "file":
		s, err := asString(raw)
		if err != nil {
			return nil, err
		}
		return types.StringValue(s), nil
	}
	return nil, fmt.Errorf("kind %q cannot be decoded", f.Kind)
}

// decodeObjects reads a list of objects, keeping only the members the data
// model names: NetBox returns cable terminations with the terminated object
// nested beside object_type and object_id.
func decodeObjects(f *ir.Field, raw any) (attr.Value, error) {
	items, ok := raw.([]any)
	if !ok {
		return nil, fmt.Errorf("expected a list, got %T", raw)
	}
	ot := objectItemType(f)
	elems := make([]attr.Value, 0, len(items))
	for _, item := range items {
		m, ok := item.(map[string]any)
		if !ok {
			return nil, fmt.Errorf("expected an object, got %T", item)
		}
		values := make(map[string]attr.Value, len(f.Items))
		for name, it := range f.Items {
			v, err := decodeItem(it, ot.AttrTypes[name], m[name])
			if err != nil {
				return nil, fmt.Errorf("%s: %w", name, err)
			}
			values[name] = v
		}
		obj, d := types.ObjectValue(ot.AttrTypes, values)
		if d.HasError() {
			return nil, fmt.Errorf("building object: %v", d)
		}
		elems = append(elems, obj)
	}
	list, d := types.ListValue(ot, elems)
	if d.HasError() {
		return nil, fmt.Errorf("building list: %v", d)
	}
	return list, nil
}

func decodeItem(it *ir.Item, t attr.Type, raw any) (attr.Value, error) {
	if raw == nil {
		return nullOf(t), nil
	}
	switch t {
	case types.Int64Type:
		source := unwrapChoice(raw)
		if it.Kind == "ref" {
			source = unwrapRef(raw)
		}
		n, err := asInt(source)
		if err != nil {
			return nil, err
		}
		return types.Int64Value(n), nil
	case types.Float64Type:
		x, err := asFloat(raw)
		if err != nil {
			return nil, err
		}
		return types.Float64Value(x), nil
	case types.BoolType:
		b, ok := raw.(bool)
		if !ok {
			return nil, fmt.Errorf("expected a boolean, got %T", raw)
		}
		return types.BoolValue(b), nil
	}
	s, err := asString(unwrapChoice(raw))
	if err != nil {
		return nil, err
	}
	return types.StringValue(s), nil
}

func decodeCollection(kind string, t attr.Type, raw any) (attr.Value, error) {
	items, ok := raw.([]any)
	if !ok {
		return nil, fmt.Errorf("expected a list, got %T", raw)
	}
	var elemType attr.Type
	switch tt := t.(type) {
	case types.SetType:
		elemType = tt.ElemType
	case types.ListType:
		elemType = tt.ElemType
	}
	elems := make([]attr.Value, 0, len(items))
	for _, item := range items {
		var (
			e   attr.Value
			err error
		)
		switch kind {
		case "ref_set":
			var n int64
			n, err = asInt(unwrapRef(item))
			e = types.Int64Value(n)
		case "string_set", "string_list":
			var s string
			s, err = asString(item)
			e = types.StringValue(s)
		case "tag_names":
			var s string
			if m, ok := item.(map[string]any); ok {
				s, err = asString(m["name"])
			} else {
				s, err = asString(item)
			}
			e = types.StringValue(s)
		case "int_list":
			var n int64
			n, err = asInt(item)
			e = types.Int64Value(n)
		case "json_list":
			e = jsontypes.NewNormalizedValue(canonicalJSON(item))
		case "string_list_list":
			e, err = decodeCollection("string_list", elemType, item)
		case "int_list_list":
			e, err = decodeCollection("int_list", elemType, item)
		}
		if err != nil {
			return nil, err
		}
		elems = append(elems, e)
	}
	switch tt := t.(type) {
	case types.SetType:
		v, d := types.SetValue(tt.ElemType, elems)
		if d.HasError() {
			return nil, fmt.Errorf("building set: %v", d)
		}
		return v, nil
	case types.ListType:
		v, d := types.ListValue(tt.ElemType, elems)
		if d.HasError() {
			return nil, fmt.Errorf("building list: %v", d)
		}
		return v, nil
	}
	return nil, fmt.Errorf("unexpected collection type %T", t)
}

// polymorphicFromJSON reads a read-only generic foreign key from its two
// writable halves, which NetBox returns alongside it.
func polymorphicFromJSON(f *ir.Field, obj map[string]any) attr.Value {
	if f.Polymorphic == nil {
		return types.ObjectNull(polymorphicType.AttrTypes)
	}
	typ, _ := obj[f.Polymorphic.TypeField].(string)
	id, err := asInt(obj[f.Polymorphic.IDField])
	if typ == "" || err != nil {
		return types.ObjectNull(polymorphicType.AttrTypes)
	}
	return types.ObjectValueMust(polymorphicType.AttrTypes, map[string]attr.Value{
		"type": types.StringValue(typ),
		"id":   types.Int64Value(id),
	})
}

// jsonFromAPI compares NetBox's JSON with the prior value on the keys and
// positions the practitioner wrote, after collapsing NetBox's nested
// representations (a reference as {id, url, display}, a choice as
// {value, label}) back to the scalars it accepts on write.
func jsonFromAPI(raw any, prior attr.Value) (attr.Value, error) {
	if !known(prior) {
		return jsonValue(raw), nil
	}
	// Without a parseable prior there is no shape to compare against, so
	// NetBox's value stands as it is.
	if p, ok := prior.(jsontypes.Normalized); ok {
		if priorValue, err := parseJSON(p.ValueString()); err == nil {
			projected := project(priorValue, raw)
			if canonicalJSON(projected) == canonicalJSON(priorValue) {
				return prior, nil
			}
			return jsonValue(projected), nil
		}
	}
	return jsonValue(raw), nil
}

func jsonValue(v any) attr.Value {
	if v == nil {
		return jsontypes.NewNormalizedNull()
	}
	return jsontypes.NewNormalizedValue(canonicalJSON(v))
}

func project(prior, server any) any {
	switch p := prior.(type) {
	case map[string]any:
		s, ok := server.(map[string]any)
		if !ok {
			return server
		}
		out := make(map[string]any, len(p))
		for k, pv := range p {
			if sv, ok := s[k]; ok {
				out[k] = project(pv, sv)
			}
		}
		return out
	case []any:
		s, ok := server.([]any)
		if !ok || len(s) != len(p) {
			return server
		}
		out := make([]any, len(s))
		for i := range s {
			out[i] = project(p[i], s[i])
		}
		return out
	default:
		if m, ok := server.(map[string]any); ok {
			if id, ok := m["id"]; ok {
				return id
			}
			if value, ok := m["value"]; ok {
				return value
			}
		}
		return server
	}
}

func parseJSON(s string) (any, error) {
	dec := json.NewDecoder(strings.NewReader(s))
	dec.UseNumber()
	var v any
	err := dec.Decode(&v)
	return v, err
}

// canonicalJSON encodes with sorted keys and NetBox's numbers kept exact.
func canonicalJSON(v any) string {
	var buf bytes.Buffer
	writeCanonical(&buf, v)
	return buf.String()
}

func writeCanonical(buf *bytes.Buffer, v any) {
	switch x := v.(type) {
	case map[string]any:
		keys := make([]string, 0, len(x))
		for k := range x {
			keys = append(keys, k)
		}
		sort.Strings(keys)
		buf.WriteByte('{')
		for i, k := range keys {
			if i > 0 {
				buf.WriteByte(',')
			}
			kb, _ := json.Marshal(k)
			buf.Write(kb)
			buf.WriteByte(':')
			writeCanonical(buf, x[k])
		}
		buf.WriteByte('}')
	case []any:
		buf.WriteByte('[')
		for i, e := range x {
			if i > 0 {
				buf.WriteByte(',')
			}
			writeCanonical(buf, e)
		}
		buf.WriteByte(']')
	case json.Number:
		buf.WriteString(x.String())
	default:
		b, _ := json.Marshal(x)
		buf.Write(b)
	}
}

func unwrapRef(raw any) any {
	if m, ok := raw.(map[string]any); ok {
		return m["id"]
	}
	return raw
}

func unwrapChoice(raw any) any {
	if m, ok := raw.(map[string]any); ok {
		if v, ok := m["value"]; ok {
			return v
		}
	}
	return raw
}

func asString(raw any) (string, error) {
	switch v := raw.(type) {
	case string:
		return v, nil
	case json.Number:
		return v.String(), nil
	case bool:
		return strconv.FormatBool(v), nil
	}
	return "", fmt.Errorf("expected a string, got %T", raw)
}

func asInt(raw any) (int64, error) {
	switch v := raw.(type) {
	case json.Number:
		return v.Int64()
	case float64:
		return int64(v), nil
	case string:
		return strconv.ParseInt(v, 10, 64)
	}
	return 0, fmt.Errorf("expected an integer, got %T", raw)
}

func asFloat(raw any) (float64, error) {
	switch v := raw.(type) {
	case json.Number:
		return v.Float64()
	case float64:
		return v, nil
	case string:
		// DRF serialises decimals as strings unless told otherwise.
		return strconv.ParseFloat(v, 64)
	}
	return 0, fmt.Errorf("expected a number, got %T", raw)
}

// semanticallyEqual reports whether NetBox's stored value means the same as
// the prior one. Only rewrites the data model says NetBox makes are tolerated;
// anything else is real drift.
func semanticallyEqual(f *ir.Field, prior, server attr.Value) bool {
	if prior.Equal(server) {
		return true
	}
	ps, okp := prior.(types.String)
	ss, oks := server.(types.String)
	if !okp || !oks {
		return false
	}
	if len(f.Normalisation) > 0 {
		// Apply NetBox's own steps to what was written, and compare that with
		// what it stored.
		stored, notNull := normalise(f.Normalisation, f.Format, ps.ValueString())
		if ss.IsNull() {
			return !notNull
		}
		return notNull && stored == ss.ValueString()
	}
	a, b := ps.ValueString(), ss.ValueString()
	switch f.Format {
	case "ipaddress", "ipnetwork":
		pa, errA := netip.ParsePrefix(a)
		pb, errB := netip.ParsePrefix(b)
		return errA == nil && errB == nil && pa == pb
	case "datetime":
		ta, errA := time.Parse(time.RFC3339Nano, a)
		tb, errB := time.Parse(time.RFC3339Nano, b)
		return errA == nil && errB == nil && ta.Equal(tb)
	}
	return false
}

// toJSON converts a known Terraform value to what NetBox accepts on write.
func toJSON(f *ir.Field, v attr.Value) (any, error) {
	if f.Kind == "tag_names" {
		set, ok := v.(types.Set)
		if !ok {
			return nil, fmt.Errorf("%s: expected a set of tag names", f.API)
		}
		var names []string
		for _, e := range set.Elements() {
			if s, ok := e.(types.String); ok {
				names = append(names, s.ValueString())
			}
		}
		return tagObjects(names), nil
	}
	out, err := valueToJSON(v)
	if err != nil {
		return nil, fmt.Errorf("%s: %w", f.API, err)
	}
	return out, nil
}

func valueToJSON(v attr.Value) (any, error) {
	switch x := v.(type) {
	case jsontypes.Normalized:
		return parseJSON(x.ValueString())
	case types.String:
		return x.ValueString(), nil
	case types.Int64:
		return x.ValueInt64(), nil
	case types.Float64:
		return x.ValueFloat64(), nil
	case types.Bool:
		return x.ValueBool(), nil
	case types.Set:
		return elementsToJSON(x.Elements())
	case types.List:
		return elementsToJSON(x.Elements())
	case types.Object:
		out := map[string]any{}
		for name, member := range x.Attributes() {
			if !known(member) {
				continue
			}
			j, err := valueToJSON(member)
			if err != nil {
				return nil, fmt.Errorf("%s: %w", name, err)
			}
			out[name] = j
		}
		return out, nil
	}
	return nil, fmt.Errorf("cannot write a %T", v)
}

// normalise applies NetBox's write normalisation to a value, step by step, as
// the data model's README defines each step. It returns false where the value
// is stored as null, which ends the sequence.
func normalise(steps []string, format, v string) (string, bool) {
	for _, step := range steps {
		switch step {
		case "strip":
			v = strings.TrimFunc(v, pythonSpace)
		case "lowercase":
			v = strings.ToLower(v)
		case "uppercase":
			v = strings.ToUpper(v)
		case "empty_to_null":
			if v == "" {
				return "", false
			}
		case "uppercase_hex_colon":
			if s, ok := hexColon(v, format); ok {
				v = s
			}
		}
	}
	return v, true
}

// pythonSpace is whitespace as Python's str.strip() removes it, which is what
// DRF's CharField uses and wider than Go's unicode.IsSpace.
func pythonSpace(r rune) bool {
	switch {
	case r >= 0x09 && r <= 0x0D, r >= 0x1C && r <= 0x20, r == 0x85, r == 0xA0, r == 0x1680,
		r >= 0x2000 && r <= 0x200A, r == 0x2028, r == 0x2029, r == 0x202F, r == 0x205F, r == 0x3000:
		return true
	}
	return false
}

// hexColon is NetBox's MAC and WWN form, as netaddr reads it: spaces removed,
// each group padded to its width, written as upper-case octets joined by
// colons. A value in no notation NetBox reads is refused by NetBox rather
// than rewritten, so it is returned unchanged.
func hexColon(v, format string) (string, bool) {
	v = strings.ReplaceAll(v, " ", "")
	octets := 6
	if format == "wwn" {
		octets = 8
	}
	isHex := func(s string) bool {
		if s == "" {
			return false
		}
		for _, r := range s {
			if !strings.ContainsRune("0123456789abcdefABCDEF", r) {
				return false
			}
		}
		return true
	}

	var digits string
	if isHex(v) {
		switch {
		case len(v) == 2*octets:
			digits = v
		case format != "wwn" && len(v) == 11:
			digits = "0" + v
		default:
			return "", false
		}
	} else {
		sep := ""
		for _, s := range []string{":", "-", "."} {
			if strings.Contains(v, s) {
				if sep != "" {
					return "", false
				}
				sep = s
			}
		}
		if sep == "" {
			return "", false
		}
		groups := strings.Split(v, sep)
		var width, least int
		switch {
		case len(groups) == octets && sep != ".":
			width, least = 2, 1
		case len(groups) == octets/2:
			width, least = 4, 1
		case format != "wwn" && len(groups) == 2 && sep != ".":
			width, least = 6, 5
		default:
			return "", false
		}
		for _, g := range groups {
			if !isHex(g) || len(g) > width || len(g) < least {
				return "", false
			}
			digits += strings.Repeat("0", width-len(g)) + g
		}
	}

	digits = strings.ToUpper(digits)
	parts := make([]string, 0, len(digits)/2)
	for i := 0; i+1 < len(digits); i += 2 {
		parts = append(parts, digits[i:i+2])
	}
	return strings.Join(parts, ":"), true
}

func elementsToJSON(elems []attr.Value) ([]any, error) {
	out := make([]any, 0, len(elems))
	for _, e := range elems {
		j, err := valueToJSON(e)
		if err != nil {
			return nil, err
		}
		out = append(out, j)
	}
	return out, nil
}

// tagObjects is how NetBox takes tags by name.
func tagObjects(names []string) []any {
	out := make([]any, 0, len(names))
	for _, n := range names {
		out = append(out, map[string]any{"name": n})
	}
	return out
}

// clearValue is what NetBox needs to remove a value the plan no longer sets.
func clearValue(f *ir.Field, target ir.Version) (any, bool) {
	switch f.Kind {
	case "ref_set", "string_set", "string_list", "int_list", "json_list", "string_list_list", "int_list_list", "tag_names", "object_list":
		return []any{}, true
	case "json":
		if f.ClearOn(target) == "null" {
			return nil, true
		}
		return map[string]any{}, true
	}
	switch f.ClearOn(target) {
	case "null":
		return nil, true
	case "empty_string":
		return "", true
	}
	return nil, false
}

// defaultValue is a static default as a plan value.
func defaultValue(def any) attr.Value {
	switch v := def.(type) {
	case string:
		return types.StringValue(v)
	case int64:
		return types.Int64Value(v)
	case float64:
		return types.Float64Value(v)
	case bool:
		return types.BoolValue(v)
	}
	return nil
}

// staticDefault turns a data-model default into a Terraform default, or
// reports that it cannot be one. Empty defaults are not defaults: NetBox's
// "unset" already reads back as null.
func staticDefault(f *ir.Field) (any, bool) {
	if !f.HasDefault || f.DefaultFromConfig || f.Default == nil || isEmpty(f.Default) {
		return nil, false
	}
	switch f.Kind {
	case "string":
		s, ok := f.Default.(string)
		return s, ok
	case "enum":
		if f.Enum != nil && f.Enum.Base == "int" {
			n, err := asInt(f.Default)
			return n, err == nil
		}
		s, ok := f.Default.(string)
		return s, ok
	case "int":
		n, err := asInt(f.Default)
		return n, err == nil
	case "float":
		x, err := asFloat(f.Default)
		return x, err == nil
	case "bool":
		b, ok := f.Default.(bool)
		return b, ok
	}
	return nil, false
}
