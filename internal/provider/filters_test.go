package provider

import (
	"strings"
	"testing"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

func TestCheckFilter(t *testing.T) {
	doc, err := ir.Load()
	if err != nil {
		t.Fatal(err)
	}
	site := doc.Models["NetBoxSite"]
	notification := doc.Models["NetBoxNotification"]
	v472, _ := ir.ParseVersion("4.7.2")

	cases := []struct {
		model  *ir.Model
		filter string
		ok     bool
		detail string
	}{
		{site, "name", true, ""},
		{site, "name__ic", true, ""},
		{site, "region_id", true, ""},
		{site, "q", true, ""},
		{site, "tag", true, ""},
		{site, "cf_owner", true, ""},
		{site, "ordering", true, ""},
		{site, "regin_id", false, `Did you mean "region_id"`},
		{site, "name__nope", false, "does not filter by"},
		{site, "cf_", false, "does not filter by"},
		{site, "limit", false, "pages through"},
		{site, "brief", false, "shape of NetBox's response"},
		{notification, "user_id", false, "takes no filters"},
	}
	for _, tc := range cases {
		t.Run(tc.model.TypeName+"/"+tc.filter, func(t *testing.T) {
			_, detail, ok := checkFilter(tc.model, tc.filter, &v472)
			if ok != tc.ok || !strings.Contains(detail, tc.detail) {
				t.Errorf("got ok=%v %q, want ok=%v containing %q", ok, detail, tc.ok, tc.detail)
			}
		})
	}
}

func TestFilterVersions(t *testing.T) {
	doc, err := ir.Load()
	if err != nil {
		t.Fatal(err)
	}
	feed := doc.Models["NetBoxPowerFeed"]
	v472, _ := ir.ParseVersion("4.7.2")
	v473, _ := ir.ParseVersion("4.7.3")
	// The location filters arrived in NetBox 4.7.3.
	if _, detail, ok := checkFilter(feed, "location_id", &v472); ok || !strings.Contains(detail, "NetBox 4.7.3") {
		t.Errorf("location_id on 4.7.2: got ok=%v %q, want a rejection naming 4.7.3", ok, detail)
	}
	if _, detail, ok := checkFilter(feed, "location_id", &v473); !ok {
		t.Errorf("location_id on 4.7.3: rejected with %q", detail)
	}
	if _, detail, ok := checkFilter(feed, "location_id", nil); !ok {
		t.Errorf("location_id with no version: rejected with %q, but some supported version has it", detail)
	}
}

func TestLookupsNeedAFilter(t *testing.T) {
	doc, err := ir.Load()
	if err != nil {
		t.Fatal(err)
	}
	site := doc.Models["NetBoxSite"]
	if f := site.FieldByName("slug"); f == nil || !lookupField(site, f) {
		t.Error("site.slug should be a lookup: it is unique on its own, and NetBox filters sites by it")
	}
	// Notifications take no filters, so a natural-key lookup would be ignored.
	notification := doc.Models["NetBoxNotification"]
	for _, f := range notification.Ordered {
		if lookupField(notification, f) {
			t.Errorf("notification.%s is a lookup, but NetBox's notification list takes no filters", f.Attr)
		}
	}
}

func TestMultipartFields(t *testing.T) {
	m := &ir.Model{Ordered: []*ir.Field{
		{API: "manufacturer", Kind: "ref"},
		{API: "object_id", Kind: "int"},
		{API: "name", Kind: "string"},
		{API: "is_full_depth", Kind: "bool"},
		{API: "tags", Kind: "tag_names"},
	}}
	fields, deferred := multipartFields(m, map[string]any{
		"manufacturer":  int64(5),
		"object_id":     int64(7),
		"name":          "photo",
		"is_full_depth": false,
		"tags":          []any{map[string]any{"name": "prod"}},
		"description":   nil,
	})
	want := map[string]string{"manufacturer.id": "5", "object_id": "7", "name": "photo", "is_full_depth": "false"}
	for k, v := range want {
		if fields[k] != v {
			t.Errorf("%s = %q, want %q", k, fields[k], v)
		}
	}
	if len(fields) != len(want) {
		t.Errorf("unexpected fields: %v", fields)
	}
	if _, ok := deferred["tags"]; !ok || len(deferred) != 1 {
		t.Errorf("deferred = %v, want only tags", deferred)
	}
}
