package migrate

import (
	"context"

	"github.com/hashicorp/terraform-plugin-framework/datasource"
	"github.com/hashicorp/terraform-plugin-framework/resource"

	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
	"github.com/netboxlabs/terraform-provider-netbox/internal/provider"
)

// Schema is what this provider's resources and data sources accept, read
// from the provider itself so the mapping cannot drift from it.
type Schema struct {
	Resources   map[string]map[string]Attr
	DataSources map[string]map[string]Attr
	// ListOf names the list data source for a single data source's model.
	ListOf map[string]string
	// Lists is each list data source's model, whose filters it takes.
	Lists map[string]*ir.Model
	// SlugSource names, for a resource with a slug, the attribute NetBox's
	// web form fills the slug from.
	SlugSource map[string]string
}

// Attr is one attribute's role.
type Attr struct {
	Optional, Required, Computed, WriteOnly bool
}

// Settable reports whether a configuration can set the attribute.
func (a Attr) Settable() bool { return a.Optional || a.Required }

// Ours reads this provider's schema.
func Ours() (*Schema, error) {
	ctx := context.Background()
	p := provider.New("migrate")()
	s := &Schema{
		Resources:   map[string]map[string]Attr{},
		DataSources: map[string]map[string]Attr{},
		ListOf:      map[string]string{},
		Lists:       map[string]*ir.Model{},
		SlugSource:  map[string]string{},
	}
	for _, f := range p.Resources(ctx) {
		r := f()
		var md resource.MetadataResponse
		r.Metadata(ctx, resource.MetadataRequest{ProviderTypeName: "netbox"}, &md)
		var sr resource.SchemaResponse
		r.Schema(ctx, resource.SchemaRequest{}, &sr)
		attrs := map[string]Attr{}
		for name, a := range sr.Schema.Attributes {
			attrs[name] = Attr{Optional: a.IsOptional(), Required: a.IsRequired(), Computed: a.IsComputed(), WriteOnly: a.IsWriteOnly()}
		}
		s.Resources[md.TypeName] = attrs
	}
	for _, f := range p.DataSources(ctx) {
		d := f()
		var md datasource.MetadataResponse
		d.Metadata(ctx, datasource.MetadataRequest{ProviderTypeName: "netbox"}, &md)
		var sr datasource.SchemaResponse
		d.Schema(ctx, datasource.SchemaRequest{}, &sr)
		attrs := map[string]Attr{}
		for name, a := range sr.Schema.Attributes {
			attrs[name] = Attr{Optional: a.IsOptional(), Required: a.IsRequired(), Computed: a.IsComputed()}
		}
		s.DataSources[md.TypeName] = attrs
	}
	doc, err := ir.Load()
	if err != nil {
		return nil, err
	}
	for _, m := range doc.Models {
		if m.DataSource && m.ListName != "" {
			s.ListOf["netbox_"+m.TypeName] = "netbox_" + m.ListName
			s.Lists["netbox_"+m.ListName] = m
		}
		if slug := m.Fields["slug"]; m.Resource && slug != nil && m.Fields[slug.SlugSource] != nil {
			s.SlugSource["netbox_"+m.TypeName] = m.Fields[slug.SlugSource].Attr
		}
	}
	return s, nil
}
