// Package migrate rewrites Terraform configurations written for the community
// NetBox provider, e-breuninger/netbox, for this one. e-breuninger.yaml says
// how for its 5.x releases and e-breuninger-6.yaml for 6.0; the provider's own
// schema says what exists.
package migrate

import (
	_ "embed"
	"fmt"
	"maps"
	"regexp"
	"slices"
	"strconv"
	"strings"

	"gopkg.in/yaml.v3"
)

var (
	//go:embed e-breuninger.yaml
	ebreuningerYAML []byte
	//go:embed e-breuninger-6.yaml
	ebreuninger6YAML []byte
)

// Mapping is how one provider's configurations become this provider's.
type Mapping struct {
	Source      string           `yaml:"source"`
	Version     string           `yaml:"version"`
	Provider    map[string]Rule  `yaml:"provider"`
	Everywhere  map[string]Rule  `yaml:"everywhere"`
	Resources   map[string]*Type `yaml:"resources"`
	DataSources map[string]*Type `yaml:"data_sources"`
}

// Type maps one resource or data source type.
type Type struct {
	To         string            `yaml:"to"`
	Attributes map[string]Rule   `yaml:"attributes"`
	Blocks     map[string]string `yaml:"blocks"`
	Defaults   map[string]any    `yaml:"defaults"`
	// Unset holds, in this provider's names, the values the community
	// provider sent when the configuration left an attribute out.
	Unset       map[string]any   `yaml:"unset"`
	By          string           `yaml:"by"`
	Default     string           `yaml:"default"`
	Variants    map[string]*Type `yaml:"variants"`
	Unsupported string           `yaml:"unsupported"`
	// ByParent picks a variant by which of these attributes is set, and
	// FamilyOf by the address family of the IP address its value refers to:
	// variants are keyed <attribute>/<4 or 6>.
	ByParent []string `yaml:"by_parent"`
	FamilyOf string   `yaml:"family_of"`

	// Data sources that list objects.
	Results        string          `yaml:"results"`
	Item           string          `yaml:"item"`
	ItemAttributes map[string]Rule `yaml:"item_attributes"`
	// Data sources that read one object: the NetBox filter for a lookup.
	Filters map[string]string `yaml:"filters"`
}

// Rule maps one attribute. A plain string in the YAML is a rename.
type Rule struct {
	To   string            `yaml:"to"`
	Set  map[string]string `yaml:"set"`
	List bool              `yaml:"list"`
	Drop string            `yaml:"drop"`
	// Note is reported, once per module, where the attribute is set.
	Note string `yaml:"note"`
	// For rewrites each item of a list: [for item in <value> : <For>].
	For string `yaml:"for"`
	// Terminations turns a cable side, an {object_type, ids} object, into
	// a list of {object_type, object_id} terminations.
	Terminations bool `yaml:"terminations"`
}

func (r *Rule) UnmarshalYAML(n *yaml.Node) error {
	if n.Kind == yaml.ScalarNode {
		r.To = n.Value
		return nil
	}
	type plain Rule
	return n.Decode((*plain)(r))
}

// Root is the attribute a rule writes: allocate_from for
// allocate_from.prefix, rear_ports for rear_ports[0].rear_port.
func (r Rule) Root() string {
	if i := strings.IndexAny(r.To, ".["); i >= 0 {
		return r.To[:i]
	}
	return r.To
}

// EBreuninger is the mapping from the community provider's 5.x releases.
func EBreuninger() (*Mapping, error) { return parseMapping("e-breuninger.yaml", ebreuningerYAML) }

// Mappings are the mappings from every community release line this rewrites,
// oldest first.
func Mappings() ([]*Mapping, error) {
	five, err := EBreuninger()
	if err != nil {
		return nil, err
	}
	six, err := parseMapping("e-breuninger-6.yaml", ebreuninger6YAML)
	if err != nil {
		return nil, err
	}
	return []*Mapping{five, six}, nil
}

// MappingFor is the mapping from a major version of the community provider.
func MappingFor(major int) (*Mapping, error) {
	all, err := Mappings()
	if err != nil {
		return nil, err
	}
	for _, m := range all {
		if m.Major() == major {
			return m, nil
		}
	}
	return nil, fmt.Errorf("netbox-migrate rewrites e-breuninger/netbox 5.x and 6.x, not %d.x", major)
}

func parseMapping(name string, data []byte) (*Mapping, error) {
	var m Mapping
	if err := yaml.Unmarshal(data, &m); err != nil {
		return nil, fmt.Errorf("reading %s: %w", name, err)
	}
	return &m, nil
}

// Major is the community provider's major version the mapping is from.
func (m *Mapping) Major() int {
	n, _ := strconv.Atoi(strings.SplitN(m.Version, ".", 2)[0])
	return n
}

// A version counts only in the same block as the provider source. Allowing a
// brace between them reads Terraform's required_version, which comes first in
// the terraform block, and misses the provider constraint that follows.
var versionConstraint = regexp.MustCompile(`source\s*=\s*"(?:registry\.(?:terraform\.io|opentofu\.org)/)?e-breuninger/netbox"[^{}]*?version\s*=\s*"([^"]*)"|version\s*=\s*"([^"]*)"[^{}]*?source\s*=\s*"(?:registry\.(?:terraform\.io|opentofu\.org)/)?e-breuninger/netbox"`)

var majorInConstraint = regexp.MustCompile(`(?:^|[^\d.])(\d+)\.`)

// DetectMajor reads the community provider's major version from the version
// constraints the files give e-breuninger/netbox: the highest one named, and
// the earliest file that names it, or 0 when none does.
func DetectMajor(files map[string][]byte) (int, string) {
	major, where := 0, ""
	for _, path := range slices.Sorted(maps.Keys(files)) {
		for _, m := range versionConstraint.FindAllSubmatch(files[path], -1) {
			constraint := string(m[1]) + string(m[2])
			for _, v := range majorInConstraint.FindAllStringSubmatch(constraint, -1) {
				n, err := strconv.Atoi(v[1])
				if err != nil || n <= major {
					continue
				}
				major, where = n, path
			}
		}
	}
	return major, where
}

// target is the type a block becomes: To, or the same name.
func (t *Type) target(source string) string {
	if t != nil && t.To != "" {
		return t.To
	}
	return source
}
