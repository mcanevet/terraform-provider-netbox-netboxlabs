package provider

import (
	"context"
	"strings"
	"testing"

	rschema "github.com/hashicorp/terraform-plugin-framework/resource/schema"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/int64planmodifier"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

// TestResolveVersion covers ADR-3's three cases: a known version, a newer
// patch in the supported series, and anything outside it.
func TestResolveVersion(t *testing.T) {
	doc := &ir.IR{NetBoxVersions: []string{"4.7.0", "4.7.1", "4.7.2"}}
	cases := []struct {
		reported string
		target   string
		warns    bool
		fails    bool
	}{
		{"4.7.1", "4.7.1", false, false},
		{"4.7.2-Docker-5.1.1", "4.7.2", false, false},
		{"4.7.9", "4.7.2", true, false},
		{"4.6.10", "", false, true},
		{"4.8.0", "", false, true},
		{"5.0.0", "", false, true},
		{"not a version", "", false, true},
	}
	for _, tc := range cases {
		t.Run(tc.reported, func(t *testing.T) {
			target, warning, err := resolveVersion(doc, tc.reported)
			if tc.fails {
				if err == nil {
					t.Fatalf("want an error, got target %s", target)
				}
				return
			}
			if err != nil {
				t.Fatal(err)
			}
			if target.String() != tc.target {
				t.Errorf("target %s, want %s", target, tc.target)
			}
			if (warning != "") != tc.warns {
				t.Errorf("warning %q, want warning: %v", warning, tc.warns)
			}
		})
	}
}

// TestSchemasAreValid builds every resource and data source schema from the
// compiled model, which is what Terraform would reject first if the model and
// the runtime disagreed.
func TestSchemasAreValid(t *testing.T) {
	doc, err := ir.Load()
	if err != nil {
		t.Fatal(err)
	}
	var resources, dataSources int
	for _, m := range doc.Sorted() {
		if m.Resource {
			s := resourceSchema(doc, m)
			if _, ok := s.Attributes["id"]; !ok {
				t.Errorf("%s: resource schema has no id", m.TypeName)
			}
			resources++
		}
		if m.DataSource {
			dataSourceSchema(m)
			dataSources++
		}
		for _, f := range m.Ordered {
			if strings.ContainsAny(f.Attr, "-. ") {
				t.Errorf("%s.%s: not a valid Terraform attribute name", m.TypeName, f.Attr)
			}
		}
	}
	if resources == 0 || dataSources == 0 {
		t.Fatalf("built %d resources and %d data sources from the IR", resources, dataSources)
	}
}

// TestDefaultFixedAtCreate checks that a token's version, which NetBox fixes
// when the token is created, takes its default on create only: an existing v1
// token left unset must keep version 1 rather than plan a replacement.
func TestDefaultFixedAtCreate(t *testing.T) {
	doc := loadIR(t)
	m := doc.Models["NetBoxToken"]
	f := m.FieldByName("version")
	if def, ok := createDefault(doc, m, f); !ok || def != int64(2) {
		t.Fatalf("createDefault = %v, %v; want 2, true", def, ok)
	}
	a, ok := resourceSchema(doc, m).Attributes["version"].(rschema.Int64Attribute)
	if !ok {
		t.Fatal("version is not an Int64Attribute")
	}
	if !a.Optional || !a.Computed || a.Default != nil {
		t.Errorf("version: optional %v, computed %v, default %v; want optional and computed with no schema default", a.Optional, a.Computed, a.Default)
	}
	var keeps, replaces bool
	for _, mod := range a.PlanModifiers {
		switch mod.Description(context.Background()) {
		case int64planmodifier.UseStateForUnknown().Description(context.Background()):
			keeps = true
		case int64planmodifier.RequiresReplace().Description(context.Background()):
			replaces = true
		}
	}
	if !keeps || !replaces {
		t.Errorf("version: keeps state %v, requires replace %v; want both", keeps, replaces)
	}
	if _, ok := createDefault(doc, m, m.FieldByName("write_enabled")); ok {
		t.Error("write_enabled can change after create, so its default is an ordinary one")
	}
}
