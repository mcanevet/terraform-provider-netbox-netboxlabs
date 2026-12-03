// Package ir is the provider's model: every NetBox model and field the
// provider exposes. tooling/compile_ir.py compiles the data models, and
// tooling/gen_models.py writes the values this package reads as Go literals
// in models_gen.go. The provider does not parse a model document at startup.
//
// The provider has no per-resource code. Resources and data sources are
// configured entirely from this model.
package ir

import (
	"encoding/json"
	"fmt"
	"sort"
	"strconv"
	"strings"
)

// Version is a NetBox release as major, minor, patch.
type Version [3]int

func ParseVersion(s string) (Version, error) {
	var v Version
	parts := strings.SplitN(strings.TrimPrefix(s, "v"), ".", 3)
	if len(parts) != 3 {
		return v, fmt.Errorf("not a NetBox version: %q", s)
	}
	for i, p := range parts {
		// NetBox can report suffixes such as 4.7.2-Docker-3.4.1.
		digits := strings.TrimFunc(p, func(r rune) bool { return r < '0' || r > '9' })
		if end := strings.IndexFunc(digits, func(r rune) bool { return r < '0' || r > '9' }); end >= 0 {
			digits = digits[:end]
		}
		n, err := strconv.Atoi(digits)
		if err != nil {
			return v, fmt.Errorf("not a NetBox version: %q", s)
		}
		v[i] = n
	}
	return v, nil
}

func (v Version) String() string { return fmt.Sprintf("%d.%d.%d", v[0], v[1], v[2]) }

func (v Version) Less(o Version) bool {
	for i := range v {
		if v[i] != o[i] {
			return v[i] < o[i]
		}
	}
	return false
}

type IR struct {
	// IRVersion, DataModelAnomalies and NotSecrets are unused. Load leaves them empty.
	IRVersion          int
	NetBoxVersions     []string
	DataModelAnomalies []string
	Models             map[string]*Model
	Attachments        []*Attachment
	// NotSecrets lists fields, as Model.field, whose names suggest a secret
	// but that schema/operations.yaml records as holding none.
	NotSecrets []string
}

// Attachment is a resource that sets one reference on a parent object once
// both exist, for a reference NetBox only accepts to something that itself
// depends on the parent (schema/operations.yaml).
type Attachment struct {
	TypeName    string
	Model       string
	Field       string
	ParentAttr  string
	Description string
}

// Allocator is a model's allocate_from: NetBox endpoints that choose a value
// and create the object in one call (schema/operations.yaml).
type Allocator struct {
	Allocates       string
	Inherits        []string
	Sources         []*AllocSource
	Options         []*AllocOption
	ExhaustedStatus int
	RetryOnStatus   []int
	Description     string
}

type AllocSource struct {
	Attr        string
	Target      string
	Path        string
	Description string
}

type AllocOption struct {
	Attr        string
	Kind        string
	Required    bool
	Description string
}

type Model struct {
	Name        string
	TypeName    string
	Description string
	App         string
	Endpoint    string
	Resource    bool
	ManagedIn   []string
	DataSource  bool
	ListName    string
	Private     bool
	Since       string
	Until       string
	NaturalKey  []string
	// UniqueFields are the fields unique on their own in every version.
	UniqueFields []string
	Immutable    []string
	DocsURL      string
	Fields       map[string]*Field
	// AllocateFrom is set on models NetBox can allocate.
	AllocateFrom *Allocator
	// Filters is what the list endpoint filters by, nil where the data model
	// does not say. FiltersExtensibleBy "custom_fields" adds cf_<name> filters
	// for each custom field a deployment defines.
	Filters             map[string]*Filter
	FiltersExtensibleBy string

	// Fields in a stable order, for schemas and docs.
	Ordered []*Field
}

// Filter is one filter a list endpoint applies, with the lookups NetBox
// defines on it: a `name` filter with lookup `ic` also reads `name__ic`.
type Filter struct {
	Lookups []string
	// Versions lists the NetBox versions that have the filter, if not all.
	Versions []string
}

// In reports whether a NetBox version has the filter.
func (f *Filter) In(v Version) bool {
	if len(f.Versions) == 0 {
		return true
	}
	for _, s := range f.Versions {
		if pv, err := ParseVersion(s); err == nil && pv == v {
			return true
		}
	}
	return false
}

// FilterFor resolves a query parameter to the filter that reads it: the
// filter itself, or a lookup NetBox defines on it. Any cf_ parameter passes
// on a model whose filters take custom fields, since a deployment's custom
// fields cannot be listed. NetBox ignores a parameter it does not know, so
// one that resolves to nothing would match every object.
func (m *Model) FilterFor(name string) (*Filter, bool) {
	if f, ok := m.Filters[name]; ok {
		return f, true
	}
	if i := strings.LastIndex(name, "__"); i > 0 {
		if f, ok := m.Filters[name[:i]]; ok {
			for _, lookup := range f.Lookups {
				if lookup == name[i+2:] {
					return f, true
				}
			}
		}
	}
	if m.FiltersExtensibleBy == "custom_fields" && strings.HasPrefix(name, "cf_") && len(name) > len("cf_") {
		return &Filter{}, true
	}
	return nil, false
}

// FilterNames is the model's filters in order, without their lookups.
func (m *Model) FilterNames() []string {
	names := make([]string, 0, len(m.Filters))
	for name := range m.Filters {
		names = append(names, name)
	}
	sort.Strings(names)
	return names
}

// AllocatorSets reports whether an allocation chooses or inherits this field.
func (m *Model) AllocatorSets(f *Field) bool {
	a := m.AllocateFrom
	if a == nil {
		return false
	}
	if f.Attr == a.Allocates {
		return true
	}
	for _, attr := range a.Inherits {
		if f.Attr == attr {
			return true
		}
	}
	return false
}

type Field struct {
	Name              string
	Attr              string
	API               string
	Type              string
	Kind              string
	Format            string
	Target            json.RawMessage
	Enum              *Enum
	Required          bool
	RequiredIn        []string
	ReadOnly          bool
	WritableIn        []string
	WriteOnly         bool
	Clear             string
	ClearByVersion    map[string]string
	HasDefault        bool
	Default           any
	DefaultFromConfig bool
	ClearedWithout    []string
	// Normalisation lists the steps NetBox applies to a value before storing
	// it, in order, from the data model's closed vocabulary.
	Normalisation []string
	// Supplied lists the ways NetBox fills the field itself.
	Supplied         []Supplied
	ServerFilled     bool
	ReadOnlyOnUpdate bool
	Items            map[string]*Item
	Polymorphic      *Polymorphic
	Validators       Validators
	Description      string
	Since            string
	Until            string
	APIOnly          *APIOnly
	// AttachedBy names the attachment resource that can set this field.
	AttachedBy string
	// Secret marks a field that holds a secret: marked sensitive by the data
	// model, or listed in schema/operations.yaml.
	Secret bool
	// ResponseOnly marks a field responses carry and no write takes, such as
	// a count, or a token's plaintext.
	ResponseOnly bool
	// RefusedUnsetIn lists the versions that refuse a create leaving the
	// field unset, unless a WhenSent fill provides it.
	RefusedUnsetIn []string
	// SetWith is the attribute of the other half of a generic foreign key,
	// its type or its ID, which NetBox takes only together with this one.
	SetWith string
	// SlugSource, on a slug, is the field NetBox's web form fills it from.
	SlugSource string
}

// RefusedUnsetOn reports whether a version refuses a create without the field.
func (f *Field) RefusedUnsetOn(v Version) bool { return contains(f.RefusedUnsetIn, v.String()) }

type Enum struct {
	Base       string
	Values     []any
	Exhaustive bool
	ValuesIn   map[string][]string
}

type Polymorphic struct {
	TypeField string
	IDField   string
}

type APIOnly struct {
	// Kind and Writes are unused. The provider reads a non-nil APIOnly, and OnWrite.
	Kind    string
	Writes  string
	OnWrite string
}

// Supplied is one way NetBox fills a field without being sent a value.
type Supplied struct {
	Mechanism  string
	From       string
	WrittenBy  []string
	Overwrites bool
	// WhenSent names the API fields whose writes make NetBox fill this one.
	WhenSent []string
}

// Item is one member attribute of a list-of-objects field.
type Item struct {
	Kind   string
	Target json.RawMessage
	Enum   *Enum
	Format string
}

// Instruction reports an API-only field that acts on the write and is never
// returned, such as Module.adopt_components.
func (f *Field) Instruction() bool { return f.APIOnly != nil && f.APIOnly.OnWrite == "instruction" }

// Overwritten reports whether NetBox replaces a value the write carried.
func (f *Field) Overwritten() bool {
	for _, s := range f.Supplied {
		if s.Overwrites {
			return true
		}
	}
	return false
}

// WhenSent names, by data-model name, the fields whose every write makes
// NetBox fill this one again, such as a service's ports and protocol for its
// port_mappings.
func (f *Field) WhenSent() []string {
	var out []string
	for _, s := range f.Supplied {
		out = append(out, s.WhenSent...)
	}
	return out
}

// SuppliedOnce reports whether every way NetBox fills the field happens once,
// at create: a callable or serializer default. A value copied from a related
// object, or derived from other objects, can change on any later write.
func (f *Field) SuppliedOnce() bool {
	for _, s := range f.Supplied {
		if s.Mechanism != "callable_default" && s.Mechanism != "serializer_default" {
			return false
		}
	}
	return true
}

type Validators struct {
	MinValue  json.Number
	MaxValue  json.Number
	MinLength *int64
	MaxLength *int64
	Patterns  []string
	// Patterns a value must not match: NetBox's inverse_match validators.
	ForbiddenPatterns []string
	Exclude           []any
	ServerOnly        []string
}

// Load returns the compiled model.
func Load() (*IR, error) {
	return generated(), nil
}

// Sorted returns models in a stable order.
func (doc *IR) Sorted() []*Model {
	out := make([]*Model, 0, len(doc.Models))
	for _, m := range doc.Models {
		out = append(out, m)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].TypeName < out[j].TypeName })
	return out
}

// TargetModel is the referenced model for ref and ref_set fields.
func (f *Field) TargetModel() string {
	var s string
	if err := json.Unmarshal(f.Target, &s); err != nil {
		return ""
	}
	return s
}

// Writable reports whether practitioners can set the field on some version.
func (f *Field) Writable() bool { return !f.ReadOnly && f.Kind != "polymorphic" }

// FieldByName finds a field by its data-model name.
func (m *Model) FieldByName(name string) *Field { return m.Fields[name] }

func contains(list []string, v string) bool {
	for _, x := range list {
		if x == v {
			return true
		}
	}
	return false
}

// PresentIn reports whether the field exists on a NetBox version.
func (f *Field) PresentIn(v Version) bool {
	return inRange(v, f.Since, f.Until)
}

// WritableOn reports whether the field accepts writes on a NetBox version.
func (f *Field) WritableOn(v Version) bool {
	if !f.Writable() || !f.PresentIn(v) {
		return false
	}
	if len(f.WritableIn) == 0 {
		return true
	}
	return contains(f.WritableIn, v.String())
}

// RequiredOn reports whether a version requires the field on create.
func (f *Field) RequiredOn(v Version) bool {
	if len(f.RequiredIn) > 0 {
		return contains(f.RequiredIn, v.String())
	}
	return f.Required && f.PresentIn(v)
}

// ClearOn is how a set value is removed on a NetBox version.
func (f *Field) ClearOn(v Version) string {
	if c, ok := f.ClearByVersion[v.String()]; ok {
		return c
	}
	return f.Clear
}

// ManagedOn reports whether a version exposes a writable endpoint for the model.
func (m *Model) ManagedOn(v Version) bool {
	if !m.Resource || !inRange(v, m.Since, m.Until) {
		return false
	}
	if len(m.ManagedIn) == 0 {
		return true
	}
	return contains(m.ManagedIn, v.String())
}

func inRange(v Version, since, until string) bool {
	if since != "" {
		if s, err := ParseVersion(since); err == nil && v.Less(s) {
			return false
		}
	}
	if until != "" {
		if u, err := ParseVersion(until); err == nil && u.Less(v) {
			return false
		}
	}
	return true
}
