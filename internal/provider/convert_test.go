package provider

import (
	"encoding/json"
	"testing"

	"github.com/hashicorp/terraform-plugin-framework-jsontypes/jsontypes"
	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

func mustJSON(t *testing.T, s string) any {
	t.Helper()
	v, err := parseJSON(s)
	if err != nil {
		t.Fatal(err)
	}
	return v
}

func TestFromJSON(t *testing.T) {
	str := &ir.Field{API: "description", Kind: "string"}
	ref := &ir.Field{API: "vrf", Kind: "ref"}
	set := &ir.Field{API: "tags", Kind: "ref_set"}
	mac := &ir.Field{API: "mac_address", Kind: "string", Format: "macaddress", Normalisation: []string{"uppercase_hex_colon"}}
	dns := &ir.Field{API: "dns_name", Kind: "string", Normalisation: []string{"lowercase", "strip"}}
	tag := &ir.Field{API: "asset_tag", Kind: "string", Normalisation: []string{"strip", "empty_to_null"}}
	enum := &ir.Field{API: "status", Kind: "enum", Enum: &ir.Enum{Base: "string"}}

	cases := []struct {
		name    string
		field   *ir.Field
		raw     string
		present bool
		prior   attr.Value
		want    attr.Value
	}{
		{"empty string stays null when unset", str, `""`, true, types.StringNull(), types.StringNull()},
		{"empty string kept when set explicitly", str, `""`, true, types.StringValue(""), types.StringValue("")},
		{"empty list stays null when unset", set, `[]`, true, types.SetNull(types.Int64Type), types.SetNull(types.Int64Type)},
		{"nested reference collapses to its ID", ref, `{"id": 7, "url": "x", "display": "y"}`, true, types.Int64Null(), types.Int64Value(7)},
		{"choice object collapses to its value", enum, `{"value": "active", "label": "Active"}`, true, types.StringNull(), types.StringValue("active")},
		{"missing field keeps the prior value", str, `null`, false, types.StringValue("kept"), types.StringValue("kept")},
		{"MAC normalisation is not drift", mac, `"AA:BB:CC:00:11:22"`, true, types.StringValue("aa-bb-cc-00-11-22"), types.StringValue("aa-bb-cc-00-11-22")},
		{"case folding is not drift", dns, `"host.example.com"`, true, types.StringValue("Host.Example.com"), types.StringValue("Host.Example.com")},
		{"an empty value stored as null is not drift", tag, `null`, true, types.StringValue(""), types.StringValue("")},
		{"a real change is drift", str, `"new"`, true, types.StringValue("old"), types.StringValue("new")},
		{"a change normalisation does not explain is drift", dns, `"other.example.com"`, true, types.StringValue("Host.Example.com"), types.StringValue("other.example.com")},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			got, err := fromJSON(tc.field, mustJSON(t, tc.raw), tc.present, tc.prior)
			if err != nil {
				t.Fatal(err)
			}
			if !got.Equal(tc.want) {
				t.Errorf("got %v, want %v", got, tc.want)
			}
		})
	}
}

// TestNormalise follows the step definitions in the data model's README.
func TestNormalise(t *testing.T) {
	cases := []struct {
		steps  []string
		format string
		in     string
		want   string
		null   bool
	}{
		{[]string{"strip"}, "", "\x1c tidy \u3000", "tidy", false},
		{[]string{"strip", "empty_to_null"}, "", "   ", "", true},
		{[]string{"lowercase", "strip"}, "", " Host.Example.COM ", "host.example.com", false},
		{[]string{"uppercase_hex_colon"}, "macaddress", "a:b:c:d:e:f", "0A:0B:0C:0D:0E:0F", false},
		{[]string{"uppercase_hex_colon"}, "macaddress", "aabb.ccdd.eeff", "AA:BB:CC:DD:EE:FF", false},
		{[]string{"uppercase_hex_colon"}, "macaddress", "aabbcc-ddeeff", "AA:BB:CC:DD:EE:FF", false},
		{[]string{"uppercase_hex_colon"}, "macaddress", "abbccddeeff", "0A:BB:CC:DD:EE:FF", false},
		{[]string{"uppercase_hex_colon"}, "wwn", "50:01:43:80:12:34:56:78", "50:01:43:80:12:34:56:78", false},
		{[]string{"uppercase_hex_colon"}, "wwn", "5001438012345678", "50:01:43:80:12:34:56:78", false},
		{[]string{"uppercase_hex_colon"}, "macaddress", "aa:bb-cc:dd:ee:ff", "aa:bb-cc:dd:ee:ff", false},
	}
	for _, tc := range cases {
		got, notNull := normalise(tc.steps, tc.format, tc.in)
		if notNull == tc.null || (notNull && got != tc.want) {
			t.Errorf("normalise(%v, %q) = %q, null=%v; want %q, null=%v", tc.steps, tc.in, got, !notNull, tc.want, tc.null)
		}
	}
}

func TestJSONProjection(t *testing.T) {
	f := &ir.Field{API: "a_terminations", Kind: "json"}
	prior := jsontypes.NewNormalizedValue(`[{"object_type":"dcim.interface","object_id":12}]`)
	server := mustJSON(t, `[{"object_type":"dcim.interface","object_id":12,"object":{"id":12,"name":"eth0"}}]`)

	got, err := fromJSON(f, server, true, prior)
	if err != nil {
		t.Fatal(err)
	}
	if !got.Equal(prior) {
		t.Errorf("extra keys NetBox adds should not be drift; got %v", got)
	}

	changed := mustJSON(t, `[{"object_type":"dcim.interface","object_id":13}]`)
	got, err = fromJSON(f, changed, true, prior)
	if err != nil {
		t.Fatal(err)
	}
	if got.Equal(prior) {
		t.Error("a different object_id must be reported as drift")
	}
}

func TestCustomFieldsOfNullsAreEmpty(t *testing.T) {
	if !isEmpty(mustJSON(t, `{"cf_one": null, "cf_two": null}`)) {
		t.Error("an object of nulls is NetBox's unset custom fields")
	}
	if isEmpty(mustJSON(t, `{"cf_one": "x"}`)) {
		t.Error("a set custom field is not empty")
	}
	if isEmpty(json.Number("0")) || isEmpty(false) {
		t.Error("zero and false are values, not emptiness")
	}
}

func TestStaticDefault(t *testing.T) {
	cases := []struct {
		field *ir.Field
		want  any
		ok    bool
	}{
		{&ir.Field{Kind: "enum", Enum: &ir.Enum{Base: "string"}, HasDefault: true, Default: "active"}, "active", true},
		{&ir.Field{Kind: "int", HasDefault: true, Default: json.Number("1000")}, int64(1000), true},
		{&ir.Field{Kind: "bool", HasDefault: true, Default: true}, true, true},
		{&ir.Field{Kind: "json", HasDefault: true, Default: map[string]any{}}, nil, false},
		{&ir.Field{Kind: "int", HasDefault: true, Default: json.Number("5"), DefaultFromConfig: true}, nil, false},
		{&ir.Field{Kind: "string", HasDefault: true, Default: ""}, nil, false},
	}
	for _, tc := range cases {
		got, ok := staticDefault(tc.field)
		if ok != tc.ok || (ok && got != tc.want) {
			t.Errorf("staticDefault(%+v) = %v, %v; want %v, %v", tc.field, got, ok, tc.want, tc.ok)
		}
	}
}

func stringSet(t *testing.T, names ...string) types.Set {
	t.Helper()
	elems := make([]attr.Value, 0, len(names))
	for _, n := range names {
		elems = append(elems, types.StringValue(n))
	}
	s, diags := types.SetValue(types.StringType, elems)
	if diags.HasError() {
		t.Fatal(diags)
	}
	return s
}

func TestTagNames(t *testing.T) {
	tags := &ir.Field{Attr: "tags", API: "tags", Kind: "tag_names"}
	raw := mustJSON(t, `[{"id": 3, "name": "prod", "slug": "prod", "color": "aa1409"}, {"id": 4, "name": "edge"}]`)

	got, err := fromJSON(tags, raw, true, types.SetNull(types.StringType))
	if err != nil {
		t.Fatal(err)
	}
	if want := stringSet(t, "prod", "edge"); !got.Equal(want) {
		t.Errorf("read %v, want %v", got, want)
	}

	body, err := toJSON(tags, got)
	if err != nil {
		t.Fatal(err)
	}
	encoded, _ := json.Marshal(body)
	if string(encoded) != `[{"name":"prod"},{"name":"edge"}]` {
		t.Errorf("wrote %s", encoded)
	}

	cleared, ok := clearValue(tags, ir.Version{4, 7, 2})
	if list, isList := cleared.([]any); !ok || !isList || len(list) != 0 {
		t.Errorf("clear is %v", cleared)
	}
}

func TestHideDefaultTags(t *testing.T) {
	defaults := []string{"managed-by-terraform"}
	cases := []struct {
		name         string
		server       types.Set
		prior, wants attr.Value
	}{
		{"a default tag is hidden", stringSet(t, "prod", "managed-by-terraform"), types.SetNull(types.StringType), stringSet(t, "prod")},
		{"only default tags read back as unset", stringSet(t, "managed-by-terraform"), types.SetNull(types.StringType), types.SetNull(types.StringType)},
		{"a default tag the configuration lists stays", stringSet(t, "managed-by-terraform"), stringSet(t, "managed-by-terraform"), stringSet(t, "managed-by-terraform")},
		{"an explicitly empty set stays empty", stringSet(t, "managed-by-terraform"), stringSet(t), stringSet(t)},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			if got := hideDefaultTags(tc.server, tc.prior, defaults); !got.Equal(tc.wants) {
				t.Errorf("got %v, want %v", got, tc.wants)
			}
		})
	}
}
