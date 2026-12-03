package migrate

import (
	"fmt"
	"maps"
	"net/netip"
	"path/filepath"
	"regexp"
	"slices"
	"sort"
	"strings"

	"github.com/hashicorp/hcl/v2"
	"github.com/hashicorp/hcl/v2/hclsyntax"
	"github.com/hashicorp/hcl/v2/hclwrite"
	"github.com/zclconf/go-cty/cty"
)

const (
	sourceProvider = "e-breuninger/netbox"
	targetProvider = "netboxlabs/netbox"
	// MovedFile is the file each module's moved blocks are written to.
	MovedFile = "netbox_migration_moved.tf"
	// TargetVersion is the version constraint written into required_providers.
	TargetVersion = ">= 0.1.0"
)

// Note is something the rewrite left for a person to finish.
type Note struct {
	File    string
	Line    int
	Address string
	Message string
}

func (n Note) String() string {
	return fmt.Sprintf("%s:%d: %s: %s", n.File, n.Line, n.Address, n.Message)
}

// Result is one module, rewritten.
type Result struct {
	// Files holds the new content of every file that changed or was added.
	Files map[string][]byte
	Notes []Note
	// Removals are resource addresses with no equivalent here, whose state
	// `terraform state rm` must drop before the first plan.
	Removals []string
	// Moves counts the moved blocks written.
	Moves int
}

// Rewriter applies a Mapping against this provider's schema.
type Rewriter struct {
	m        *Mapping
	ours     *Schema
	singleOf map[string]string
	// blocks are the module's resource blocks by address, noted the notes
	// reported once per module, and src its files, all reset by Module.
	blocks map[string]*hclsyntax.Block
	noted  map[string]bool
	src    map[string][]byte
}

func NewRewriter(m *Mapping, ours *Schema) *Rewriter {
	rw := &Rewriter{m: m, ours: ours, singleOf: map[string]string{}}
	for single, list := range ours.ListOf {
		rw.singleOf[list] = single
	}
	return rw
}

var resourceMeta = map[string]bool{"count": true, "for_each": true, "provider": true, "depends_on": true}

// plan is what one resource or data source block becomes.
type plan struct {
	kind, source, name string
	// target is this provider's type, or "" when there is none.
	target string
	typ    *Type
	// by is the attribute that chose the variant, which the rewrite drops.
	by string
	// why explains a target of "".
	why string
	// guessed says the variant's address family could not be read, so the
	// rewrite took IPv4.
	guessed bool
	plural  bool
	// via is the list data source a single lookup goes through.
	via  string
	file string
	line int
}

func (p *plan) address() string {
	if p.kind == "data" {
		return "data." + p.source + "." + p.name
	}
	return p.source + "." + p.name
}

func (p *plan) key() string { return p.kind + "." + p.source + "." + p.name }

type parsed struct {
	path   string
	file   *hclwrite.File
	syntax *hclsyntax.Body
}

// Module rewrites one module directory's files, given as path to content.
func (rw *Rewriter) Module(dir string, files map[string][]byte) (*Result, error) {
	res := &Result{Files: map[string][]byte{}}
	var all []*parsed
	for _, path := range slices.Sorted(maps.Keys(files)) {
		src := files[path]
		wf, diags := hclwrite.ParseConfig(src, path, hcl.InitialPos)
		if diags.HasErrors() {
			return nil, fmt.Errorf("%s: %s", path, diags.Error())
		}
		sf, diags := hclsyntax.ParseConfig(src, path, hcl.InitialPos)
		if diags.HasErrors() {
			return nil, fmt.Errorf("%s: %s", path, diags.Error())
		}
		body, ok := sf.Body.(*hclsyntax.Body)
		if !ok {
			return nil, fmt.Errorf("%s: not native HCL syntax", path)
		}
		all = append(all, &parsed{path: path, file: wf, syntax: body})
	}
	syntax := map[*hclwrite.Block]*hclsyntax.Block{}
	rw.blocks, rw.noted, rw.src = map[string]*hclsyntax.Block{}, map[string]bool{}, files
	for _, f := range all {
		pair(f.file.Body(), f.syntax, syntax)
		for _, sb := range f.syntax.Blocks {
			if sb.Type == "resource" && len(sb.Labels) == 2 {
				rw.blocks[sb.Labels[0]+"."+sb.Labels[1]] = sb
			}
		}
	}

	plans := map[string]*plan{}
	for _, f := range all {
		for i, b := range f.file.Body().Blocks() {
			labels := b.Labels()
			if (b.Type() != "resource" && b.Type() != "data") || len(labels) != 2 || !strings.HasPrefix(labels[0], "netbox_") {
				continue
			}
			sb := f.syntax.Blocks[i]
			p := rw.plan(b.Type(), labels[0], labels[1], sb)
			p.file, p.line = f.path, sb.TypeRange.Start.Line
			plans[p.key()] = p
		}
	}

	var moved []*plan
	for _, f := range all {
		body := f.file.Body()
		for i, b := range body.Blocks() {
			sb := f.syntax.Blocks[i]
			switch {
			case b.Type() == "terraform":
				rw.requiredProviders(b, sb, f.path, res)
			case b.Type() == "provider" && slices.Equal(b.Labels(), []string{"netbox"}):
				rw.providerBlock(b, sb, f.path, res)
			case b.Type() == "resource" || b.Type() == "data":
				labels := b.Labels()
				if len(labels) != 2 {
					continue
				}
				p := plans[b.Type()+"."+labels[0]+"."+labels[1]]
				if p == nil {
					continue
				}
				if p.target == "" {
					rw.commentOut(body, b, p, res)
					continue
				}
				if p.kind == "resource" {
					rw.resource(p, b, sb, res)
					if p.target != p.source {
						moved = append(moved, p)
					}
				} else {
					rw.dataSource(p, b, sb, res)
				}
			}
		}
	}

	locals := rw.localValues(all, plans)
	for _, f := range all {
		rw.references(f.file.Body(), f.syntax, syntax, pos{file: f.path}, plans, nil, locals, res)
	}

	for _, f := range all {
		out := hclwrite.Format(f.file.Bytes())
		if string(out) != string(files[f.path]) {
			res.Files[f.path] = out
		}
	}
	if len(moved) > 0 {
		res.Files[filepath.Join(dir, MovedFile)] = movedBlocks(moved)
		res.Moves = len(moved)
	}
	sort.Slice(res.Notes, func(i, j int) bool {
		if res.Notes[i].File != res.Notes[j].File {
			return res.Notes[i].File < res.Notes[j].File
		}
		return res.Notes[i].Line < res.Notes[j].Line
	})
	return res, nil
}

// localValue is a local that holds a migrated object: the object itself, one
// item of a list, or the list.
type localValue struct {
	p          *plan
	item, list bool
}

// localValues binds each local whose expression is a migrated object, or
// another such local, so attribute reads on it are rewritten with the object's.
func (rw *Rewriter) localValues(all []*parsed, plans map[string]*plan) map[string]localValue {
	exprs := map[string]hclsyntax.Expression{}
	for _, f := range all {
		for _, b := range f.syntax.Blocks {
			if b.Type != "locals" {
				continue
			}
			for name, a := range b.Body.Attributes {
				exprs[name] = a.Expr
			}
		}
	}
	bound := map[string]localValue{}
	for progress := true; progress; {
		progress = false
		for name, e := range exprs {
			if _, ok := bound[name]; ok {
				continue
			}
			v, ok := rw.localValueOf(e, plans, bound)
			if !ok {
				continue
			}
			bound[name] = v
			progress = true
		}
	}
	return bound
}

func (rw *Rewriter) localValueOf(e hclsyntax.Expression, plans map[string]*plan, bound map[string]localValue) (localValue, bool) {
	switch e := e.(type) {
	case *hclsyntax.ScopeTraversalExpr:
		return traversalValue(e.Traversal, plans, bound)
	case *hclsyntax.RelativeTraversalExpr:
		base, ok := rw.localValueOf(e.Source, plans, bound)
		if !ok {
			return localValue{}, false
		}
		return narrowLocal(base, e.Traversal)
	default:
		return localValue{}, false
	}
}

func traversalValue(t hcl.Traversal, plans map[string]*plan, bound map[string]localValue) (localValue, bool) {
	if len(t) == 0 {
		return localValue{}, false
	}
	root, ok := t[0].(hcl.TraverseRoot)
	if !ok {
		return localValue{}, false
	}
	if root.Name == "local" {
		attr, ok := attrAt(t, 1)
		if !ok {
			return localValue{}, false
		}
		v, ok := bound[attr]
		if !ok {
			return localValue{}, false
		}
		return narrowLocal(v, t[2:])
	}
	kind := "resource"
	typ, name := root.Name, ""
	var rest hcl.Traversal
	if root.Name == "data" {
		kind = "data"
		var ok1, ok2 bool
		typ, ok1 = attrAt(t, 1)
		name, ok2 = attrAt(t, 2)
		if !ok1 || !ok2 {
			return localValue{}, false
		}
		rest = t[3:]
	} else if !strings.HasPrefix(root.Name, "netbox_") {
		return localValue{}, false
	} else {
		var ok bool
		name, ok = attrAt(t, 1)
		if !ok {
			return localValue{}, false
		}
		rest = t[2:]
	}
	p := plans[kind+"."+typ+"."+name]
	if p == nil || p.target == "" {
		return localValue{}, false
	}
	return narrowLocal(localValue{p: p}, rest)
}

func attrAt(t hcl.Traversal, i int) (string, bool) {
	if i >= len(t) {
		return "", false
	}
	a, ok := t[i].(hcl.TraverseAttr)
	if !ok {
		return "", false
	}
	return a.Name, true
}

// narrowLocal applies the remaining traversal: the list's result attribute and
// an index select an item, and an index on the object itself keeps it.
func narrowLocal(v localValue, rest hcl.Traversal) (localValue, bool) {
	if len(rest) == 0 {
		return v, true
	}
	if _, ok := rest[0].(hcl.TraverseIndex); ok {
		switch {
		case v.list:
			v.list, v.item = false, true
		case v.item:
			return localValue{}, false
		}
		return narrowLocal(v, rest[1:])
	}
	name, ok := attrAt(rest, 0)
	if !ok {
		return localValue{}, false
	}
	results := ""
	if v.p.typ != nil {
		results = v.p.typ.Results
	}
	if !v.item && !v.list && v.p.plural && name == results {
		v.list = true
		return narrowLocal(v, rest[1:])
	}
	return localValue{}, false
}

// plan decides what a block becomes.
func (rw *Rewriter) plan(kind, source, name string, sb *hclsyntax.Block) *plan {
	p := &plan{kind: kind, source: source, name: name}
	types := rw.m.Resources
	ours := rw.ours.Resources
	if kind == "data" {
		types, ours = rw.m.DataSources, rw.ours.DataSources
	}
	t := types[source]
	switch {
	case t != nil && t.Unsupported != "":
		p.why = t.Unsupported
		return p
	case t != nil && len(t.ByParent) > 0:
		parent := ""
		for _, a := range t.ByParent {
			if _, ok := sb.Body.Attributes[a]; ok {
				parent = a
				break
			}
		}
		family := rw.family(sb, t.FamilyOf)
		if family == "" {
			family, p.guessed = "4", true
		}
		if t = t.Variants[parent+"/"+family]; t == nil {
			p.why = fmt.Sprintf("it sets none of %s", strings.Join(types[source].ByParent, ", "))
			return p
		}
	case t != nil && t.By != "":
		p.by = t.By
		value := t.Default
		if a, ok := sb.Body.Attributes[t.By]; ok {
			v, ok := literal(a.Expr)
			if !ok {
				p.why = fmt.Sprintf("its %s is not a literal, so which of this provider's resources it becomes cannot be decided", t.By)
				return p
			}
			value = v
		}
		if t = t.Variants[value]; t == nil {
			p.why = fmt.Sprintf("this provider has no equivalent for %s = %s", p.by, value)
			return p
		}
	}
	p.typ = t
	target := t.target(source)
	if _, ok := ours[target]; !ok {
		p.why = fmt.Sprintf("this provider has no %s", target)
		return p
	}
	p.target = target
	if kind == "data" {
		_, hasFilter := sb.Body.Attributes["filter"]
		_, hasFilters := sb.Body.Attributes["filters"]
		p.plural = (t != nil && t.Results != "") || hasFilter || hasFilters || len(blocksOf(sb, "filter")) > 0
		if !p.plural {
			for name := range sb.Body.Attributes {
				if resourceMeta[name] {
					continue
				}
				r, ok := rw.resolve(p, name, rw.ours.DataSources[target])
				if ok && r.Drop != "" {
					continue
				}
				if !ok || r.Root() != r.To || !rw.ours.DataSources[target][r.To].Optional {
					p.via = rw.ours.ListOf[target]
					break
				}
			}
		}
	}
	return p
}

// resolve finds the rule for one attribute against the target's attributes.
func (rw *Rewriter) resolve(p *plan, name string, attrs map[string]Attr) (Rule, bool) {
	if p.typ != nil {
		if r, ok := p.typ.Attributes[name]; ok {
			return r, true
		}
	}
	if r, ok := rw.m.Everywhere[name]; ok {
		return r, true
	}
	return byConvention(name, attrs)
}

// byConvention maps the community provider's naming onto this provider's,
// whose references end in _id and _ids as theirs mostly do.
func byConvention(name string, attrs map[string]Attr) (Rule, bool) {
	if _, ok := attrs[name]; ok {
		return Rule{To: name}, true
	}
	for _, c := range []string{name + "_id", singular(name) + "_ids"} {
		if _, ok := attrs[c]; ok {
			return Rule{To: c}, true
		}
	}
	if base, ok := strings.CutSuffix(name, "_id"); ok {
		if _, ok := attrs[base]; ok {
			return Rule{To: base}, true
		}
	}
	if base, ok := strings.CutSuffix(name, "_ids"); ok {
		for _, c := range []string{base + "s", base} {
			if _, ok := attrs[c]; ok {
				return Rule{To: c}, true
			}
		}
	}
	if name == "color_hex" {
		if _, ok := attrs["color"]; ok {
			return Rule{To: "color"}, true
		}
	}
	return Rule{}, false
}

func (rw *Rewriter) note(res *Result, p *plan, line int, format string, args ...any) {
	res.Notes = append(res.Notes, Note{File: p.file, Line: line, Address: p.address(), Message: fmt.Sprintf(format, args...)})
}

// resource rewrites a resource block in place.
func (rw *Rewriter) resource(p *plan, b *hclwrite.Block, sb *hclsyntax.Block, res *Result) {
	body := b.Body()
	attrs := rw.ours.Resources[p.target]
	if p.by != "" {
		body.RemoveAttribute(p.by)
	}
	if p.guessed {
		rw.note(res, p, p.line, "the address family of its %s cannot be read from this module, so it became %s; an IPv6 address needs the _ip6 resource",
			rw.m.Resources[p.source].FamilyOf, p.target)
	}
	if from := rw.slugSource(p, sb); from != "" {
		body.SetAttributeRaw("slug", slugTokens(sb.Body.Attributes[from].Expr, body.GetAttribute(from).Expr().BuildTokens(nil)))
	}
	if p.typ != nil {
		for _, name := range slices.Sorted(maps.Keys(p.typ.Unset)) {
			if !rw.configures(p, sb, name) {
				body.SetAttributeRaw(name, hclwrite.Tokens{tok(hclsyntax.TokenIdent, fmt.Sprint(p.typ.Unset[name]))})
			}
		}
	}
	objects := newObjects()
	for _, name := range ordered(sb) {
		if resourceMeta[name] || name == p.by {
			continue
		}
		line := sb.Body.Attributes[name].SrcRange.Start.Line
		rule, ok := rw.resolve(p, name, attrs)
		expr := body.GetAttribute(name).Expr().BuildTokens(nil)
		if !ok || rule.Drop != "" {
			why := rule.Drop
			if why == "" {
				why = fmt.Sprintf("%s has no equivalent", p.target)
			}
			commentAttribute(body, name, expr, why)
			rw.note(res, p, line, "%s is commented out: %s", name, why)
			continue
		}
		if _, ok := attrs[rule.Root()]; !ok {
			commentAttribute(body, name, expr, "no target "+rule.To)
			rw.note(res, p, line, "%s maps to %s, which %s does not have", name, rule.To, p.target)
			continue
		}
		changed := false
		if name == "custom_fields" && rule.To == "custom_fields" {
			expr, changed = wrap("jsonencode", expr), true
			rw.note(res, p, line, "custom_fields is now JSON, so a custom field of a type other than text needs its value in that type, such as a number")
		}
		if rule.Note != "" {
			rw.noteOnce(res, p, line, rule.Note)
		}
		if rule.For != "" {
			expr, changed = rw.forEach(sb.Body.Attributes[name].Expr, expr, rule.For), true
		}
		if rule.Terminations {
			expr, changed = rw.terminations(sb.Body.Attributes[name].Expr, expr), true
		}
		if rule.List {
			expr, changed = list(expr), true
		}
		if rule.Root() != rule.To {
			objects.set(rule.To, expr)
			body.RemoveAttribute(name)
			continue
		}
		if rule.To != name {
			body.RenameAttribute(name, rule.To)
		}
		if changed {
			body.SetAttributeRaw(rule.To, expr)
		}
		for _, k := range slices.Sorted(maps.Keys(rule.Set)) {
			body.SetAttributeValue(k, cty.StringVal(rule.Set[k]))
		}
		if p.source == "netbox_user" && name == "password" {
			rw.note(res, p, line, "password is now the write-only password_wo, which Terraform never stores; add password_wo_version and change it to send a new password")
		}
	}
	if p.typ != nil {
		for _, blockType := range slices.Sorted(maps.Keys(p.typ.Blocks)) {
			var items []hclwrite.Tokens
			for _, nb := range body.Blocks() {
				if nb.Type() == blockType {
					items = append(items, objectTokens(nb.Body()))
					body.RemoveBlock(nb)
				}
			}
			if len(items) > 0 {
				body.SetAttributeRaw(p.typ.Blocks[blockType], listOf(items))
			}
		}
		objects.defaults(p.typ.Defaults)
	}
	for _, nb := range body.Blocks() {
		switch nb.Type() {
		case "lifecycle":
			rw.ignoreChanges(p, nb, attrs)
		case "dynamic", "provisioner", "connection":
			if nb.Type() == "dynamic" {
				rw.note(res, p, p.line, "the dynamic %q block is left as written; check it against %s", strings.Join(nb.Labels(), " "), p.target)
			}
		default:
			rw.note(res, p, p.line, "the nested %s block is left as written; %s has no such block", nb.Type(), p.target)
		}
	}
	objects.write(body)
	b.SetLabels([]string{p.target, p.name})
}

// slugSource is the block's attribute to make a slug from, where this provider
// requires a slug and the block leaves it out: the community provider made one,
// and NetBox's web form makes it from the field the data model names.
func (rw *Rewriter) slugSource(p *plan, sb *hclsyntax.Block) string {
	attrs := rw.ours.Resources[p.target]
	from := rw.ours.SlugSource[p.target]
	if _, set := sb.Body.Attributes["slug"]; set || from == "" || !attrs["slug"].Required {
		return ""
	}
	for _, name := range slices.Sorted(maps.Keys(sb.Body.Attributes)) {
		if r, ok := rw.resolve(p, name, attrs); ok && r.Drop == "" && r.To == from {
			return name
		}
	}
	return ""
}

// configures reports whether the block sets the attribute that becomes one of
// ours.
func (rw *Rewriter) configures(p *plan, sb *hclsyntax.Block, ours string) bool {
	for name := range sb.Body.Attributes {
		if r, ok := rw.resolve(p, name, rw.ours.Resources[p.target]); ok && r.Root() == ours {
			return true
		}
	}
	return false
}

// ignoreChanges renames the attributes a lifecycle block lists.
func (rw *Rewriter) ignoreChanges(p *plan, lb *hclwrite.Block, attrs map[string]Attr) {
	a := lb.Body().GetAttribute("ignore_changes")
	if a == nil {
		return
	}
	toks := a.Expr().BuildTokens(nil)
	for i, t := range toks {
		if t.Type != hclsyntax.TokenIdent || (i > 0 && toks[i-1].Type == hclsyntax.TokenDot) {
			continue
		}
		if r, ok := rw.resolve(p, string(t.Bytes), attrs); ok && r.Drop == "" && r.Root() == r.To {
			t.Bytes = []byte(r.To)
		}
	}
}

// dataSource rewrites a data source block in place.
func (rw *Rewriter) dataSource(p *plan, b *hclwrite.Block, sb *hclsyntax.Block, res *Result) {
	body := b.Body()
	switch {
	case p.plural:
		rw.pluralDataSource(p, b, sb, res)
		return
	case p.via != "":
		filters := newFilters()
		anchor := ""
		for _, name := range ordered(sb) {
			if resourceMeta[name] || rw.dropped(p, b, sb, name, res) {
				continue
			}
			expr := body.GetAttribute(name).Expr().BuildTokens(nil)
			if name == "custom_fields" || name == "custom_field_filters" {
				body.RemoveAttribute(name)
				if !filters.customFields(sb.Body.Attributes[name].Expr) {
					rw.note(res, p, p.line, "%s is not a literal map, so it cannot become cf_ filters; write them as filters", name)
				}
				continue
			}
			if anchor == "" {
				anchor = name
			} else {
				body.RemoveAttribute(name)
			}
			key := name
			if p.typ != nil && p.typ.Filters[name] != "" {
				key = p.typ.Filters[name]
			}
			filters.add(key, expr)
		}
		filters.writeAt(body, anchor)
		rw.note(res, p, p.line, "%s cannot look objects up by what this configuration gives, so it searches %s with filters instead, and references read one(data.%s.%s.results)", p.target, p.via, p.via, p.name)
		b.SetLabels([]string{p.via, p.name})
		return
	}
	attrs := rw.ours.DataSources[p.target]
	for _, name := range ordered(sb) {
		if resourceMeta[name] || rw.dropped(p, b, sb, name, res) {
			continue
		}
		if r, _ := rw.resolve(p, name, attrs); r.To != name {
			body.RenameAttribute(name, r.To)
		}
	}
	b.SetLabels([]string{p.target, p.name})
}

// dropped comments out a data source attribute the mapping drops, and
// reports why.
func (rw *Rewriter) dropped(p *plan, b *hclwrite.Block, sb *hclsyntax.Block, name string, res *Result) bool {
	r, ok := rw.resolve(p, name, rw.ours.DataSources[p.target])
	if !ok || r.Drop == "" {
		return false
	}
	commentAttribute(b.Body(), name, b.Body().GetAttribute(name).Expr().BuildTokens(nil), r.Drop)
	rw.note(res, p, sb.Body.Attributes[name].SrcRange.Start.Line, "%s is commented out: %s", name, r.Drop)
	return true
}

func (rw *Rewriter) pluralDataSource(p *plan, b *hclwrite.Block, sb *hclsyntax.Block, res *Result) {
	body := b.Body()
	filters := newFilters()
	anchor := ""
	for _, nb := range body.Blocks() {
		if nb.Type() != "filter" {
			continue
		}
		name := nb.Body().GetAttribute("name")
		value := nb.Body().GetAttribute("value")
		key, ok := literalTokens(name)
		if !ok || value == nil {
			rw.note(res, p, p.line, "a filter block whose name is not a literal is left out; add it to filters")
		} else {
			filters.add(key, value.Expr().BuildTokens(nil))
		}
		body.RemoveBlock(nb)
	}
	for _, name := range ordered(sb) {
		switch {
		case resourceMeta[name] || name == "limit":
		case name == "filters":
			// 6.0's filters, a list of {name, value} objects. Kept in place.
			if rw.filterObjects(sb.Body.Attributes[name].Expr, filters) {
				anchor = name
			} else {
				rw.note(res, p, p.line, "filters is not a literal list of {name, value} objects, so it is left as written; this provider's filters is a map of lists")
			}
		case name == "name_regex":
			filters.add("name__regex", body.GetAttribute(name).Expr().BuildTokens(nil))
			if anchor == "" {
				anchor = name
			} else {
				body.RemoveAttribute(name)
			}
			rw.note(res, p, p.line, "name_regex is now a name__regex filter, which NetBox applies with PostgreSQL's regular expressions")
		default:
			expr := body.GetAttribute(name).Expr().BuildTokens(nil)
			commentAttribute(body, name, expr, "not a filter here")
			rw.note(res, p, p.line, "%s is commented out; write it as a filter", name)
		}
	}
	filters.writeAt(body, anchor)
	b.SetLabels([]string{p.target, p.name})
}

// filterObjects gathers 6.0's filters, a literal list of {name, value}
// objects with literal names, into this provider's.
func (rw *Rewriter) filterObjects(e hclsyntax.Expression, f *filters) bool {
	tuple, ok := e.(*hclsyntax.TupleConsExpr)
	if !ok {
		return false
	}
	type pair struct{ name, value string }
	var pairs []pair
	for _, item := range tuple.Exprs {
		obj, ok := item.(*hclsyntax.ObjectConsExpr)
		if !ok {
			return false
		}
		var pr pair
		for _, kv := range obj.Items {
			key, ok := literal(kv.KeyExpr)
			if !ok {
				return false
			}
			switch key {
			case "name":
				if pr.name, ok = literal(kv.ValueExpr); !ok {
					return false
				}
			case "value":
				pr.value = rw.text(kv.ValueExpr)
			}
		}
		if pr.name == "" || pr.value == "" {
			return false
		}
		pairs = append(pairs, pr)
	}
	for _, pr := range pairs {
		f.add(pr.name, rawExpr(pr.value))
	}
	return true
}

// requiredProviders points required_providers at this provider.
func (rw *Rewriter) requiredProviders(b *hclwrite.Block, sb *hclsyntax.Block, file string, res *Result) {
	for i, rp := range b.Body().Blocks() {
		if rp.Type() != "required_providers" {
			continue
		}
		for name, a := range rp.Body().Attributes() {
			line := 0
			if sa, ok := sb.Body.Blocks[i].Body.Attributes[name]; ok {
				line = sa.SrcRange.Start.Line
			}
			toks := a.Expr().BuildTokens(nil)
			found := false
			for _, t := range toks {
				if t.Type == hclsyntax.TokenQuotedLit && strings.EqualFold(string(t.Bytes), sourceProvider) {
					t.Bytes = []byte(targetProvider)
					found = true
				}
			}
			if !found {
				continue
			}
			for i := 0; i+3 < len(toks); i++ {
				if toks[i].Type == hclsyntax.TokenIdent && string(toks[i].Bytes) == "version" && toks[i+3].Type == hclsyntax.TokenQuotedLit {
					toks[i+3].Bytes = []byte(TargetVersion)
				}
			}
			res.Notes = append(res.Notes, Note{File: file, Line: line, Address: "required_providers." + name,
				Message: fmt.Sprintf("now %s, version %q; pin the version you test with", targetProvider, TargetVersion)})
		}
	}
}

// providerBlock applies the provider settings' mapping.
func (rw *Rewriter) providerBlock(b *hclwrite.Block, sb *hclsyntax.Block, file string, res *Result) {
	body := b.Body()
	for _, name := range ordered(sb) {
		r, ok := rw.m.Provider[name]
		if !ok || r.Drop == "" {
			continue
		}
		commentAttribute(body, name, body.GetAttribute(name).Expr().BuildTokens(nil), r.Drop)
		res.Notes = append(res.Notes, Note{File: file, Line: sb.Body.Attributes[name].SrcRange.Start.Line,
			Address: "provider.netbox", Message: fmt.Sprintf("%s is commented out: %s", name, r.Drop)})
	}
}

// commentOut replaces a block this provider has no equivalent for with the
// block as a comment.
func (rw *Rewriter) commentOut(body *hclwrite.Body, b *hclwrite.Block, p *plan, res *Result) {
	text := strings.TrimRight(string(b.BuildTokens(nil).Bytes()), "\n")
	body.RemoveBlock(b)
	lines := []string{fmt.Sprintf("netbox-migrate: %s has no equivalent here: %s.", p.address(), p.why)}
	if p.kind == "resource" {
		lines = append(lines, "Drop it from the state with `terraform state rm "+p.address()+"` before planning.")
		res.Removals = append(res.Removals, p.address())
	}
	lines = append(lines, strings.Split(text, "\n")...)
	body.AppendUnstructuredTokens(comment(lines...))
	body.AppendNewline()
	rw.note(res, p, p.line, "commented out: %s", p.why)
}

func movedBlocks(plans []*plan) []byte {
	sort.Slice(plans, func(i, j int) bool { return plans[i].address() < plans[j].address() })
	f := hclwrite.NewEmptyFile()
	body := f.Body()
	body.AppendUnstructuredTokens(comment(
		"Written by netbox-migrate. These resources have different type names in this",
		"provider, so their state moves across to the new names. Keep the file until",
		"every workspace using this configuration has applied it.",
	))
	for _, p := range plans {
		body.AppendNewline()
		mb := body.AppendNewBlock("moved", nil)
		mb.Body().SetAttributeTraversal("from", hcl.Traversal{hcl.TraverseRoot{Name: p.source}, hcl.TraverseAttr{Name: p.name}})
		mb.Body().SetAttributeTraversal("to", hcl.Traversal{hcl.TraverseRoot{Name: p.target}, hcl.TraverseAttr{Name: p.name}})
	}
	return hclwrite.Format(f.Bytes())
}

// ordered is a block's attribute names in source order.
// family is the address family, "4" or "6", of the IP address an attribute
// refers to, read from the address its resource block in this module gives
// as a literal; "" when it cannot be read.
func (rw *Rewriter) family(sb *hclsyntax.Block, attr string) string {
	a, ok := sb.Body.Attributes[attr]
	if !ok {
		return ""
	}
	for _, tr := range a.Expr.Variables() {
		if len(tr) < 2 {
			continue
		}
		root, ok := tr[0].(hcl.TraverseRoot)
		name, ok2 := tr[1].(hcl.TraverseAttr)
		if !ok || !ok2 {
			continue
		}
		b := rw.blocks[root.Name+"."+name.Name]
		if b == nil {
			continue
		}
		for _, key := range []string{"ip_address", "address"} {
			v, ok := b.Body.Attributes[key]
			if !ok {
				continue
			}
			s, ok := literal(v.Expr)
			if !ok {
				continue
			}
			if ip, err := netip.ParseAddr(strings.SplitN(s, "/", 2)[0]); err == nil {
				if ip.Is4() {
					return "4"
				}
				return "6"
			}
		}
	}
	return ""
}

// noteOnce reports a note the first time a module meets it.
func (rw *Rewriter) noteOnce(res *Result, p *plan, line int, msg string) {
	if rw.noted[msg] {
		return
	}
	rw.noted[msg] = true
	rw.note(res, p, line, "%s", msg)
}

// text is the source of an expression.
func (rw *Rewriter) text(e hclsyntax.Expression) string {
	r := e.Range()
	return string(rw.src[r.Filename][r.Start.Byte:r.End.Byte])
}

// rawExpr is an HCL expression's tokens, from its source.
func rawExpr(src string) hclwrite.Tokens {
	f, diags := hclwrite.ParseConfig([]byte("x = "+src+"\n"), "", hcl.InitialPos)
	if diags.HasErrors() {
		return hclwrite.Tokens{tok(hclsyntax.TokenIdent, src)}
	}
	return f.Body().GetAttribute("x").Expr().BuildTokens(nil)
}

var itemField = regexp.MustCompile(`\bitem\.(\w+)`)

// forEach rewrites each item of a list through a template naming it item: a
// literal list of objects item by item, anything else with a for expression.
func (rw *Rewriter) forEach(e hclsyntax.Expression, expr hclwrite.Tokens, template string) hclwrite.Tokens {
	if tuple, ok := e.(*hclsyntax.TupleConsExpr); ok {
		var items []string
		for _, item := range tuple.Exprs {
			obj, ok := item.(*hclsyntax.ObjectConsExpr)
			if !ok {
				items = nil
				break
			}
			fields := map[string]string{}
			for _, kv := range obj.Items {
				if key, ok := literal(kv.KeyExpr); ok {
					fields[key] = rw.text(kv.ValueExpr)
				}
			}
			complete := true
			out := itemField.ReplaceAllStringFunc(template, func(m string) string {
				v, ok := fields[strings.TrimPrefix(m, "item.")]
				complete = complete && ok
				return v
			})
			if !complete {
				items = nil
				break
			}
			items = append(items, out)
		}
		if len(items) == len(tuple.Exprs) {
			return listExpr(tuple, items)
		}
	}
	return rawExpr(fmt.Sprintf("[for item in %s : %s]", strings.TrimSpace(string(expr.Bytes())), template))
}

// listExpr writes items as a list, one to a line where the list it replaces
// spanned lines.
func listExpr(was *hclsyntax.TupleConsExpr, items []string) hclwrite.Tokens {
	if was.SrcRange.Start.Line == was.SrcRange.End.Line || len(items) == 0 {
		return rawExpr("[" + strings.Join(items, ", ") + "]")
	}
	return rawExpr("[\n" + strings.Join(items, ",\n") + ",\n]")
}

// cableSideTypes are the object types the 6.0 cable side's per-type ID lists
// stand for.
var cableSideTypes = map[string]string{
	"device_interface_ids":    "dcim.interface",
	"front_port_ids":          "dcim.frontport",
	"rear_port_ids":           "dcim.rearport",
	"console_port_ids":        "dcim.consoleport",
	"console_server_port_ids": "dcim.consoleserverport",
	"power_port_ids":          "dcim.powerport",
	"power_outlet_ids":        "dcim.poweroutlet",
	"power_feed_ids":          "dcim.powerfeed",
	"circuit_termination_ids": "circuits.circuittermination",
}

// terminations turns a cable side, {object_type, ids} or one of its per-type
// ID lists, into this provider's list of {object_type, object_id}.
func (rw *Rewriter) terminations(e hclsyntax.Expression, expr hclwrite.Tokens) hclwrite.Tokens {
	if obj, ok := e.(*hclsyntax.ObjectConsExpr); ok {
		objectType := ""
		var ids hclsyntax.Expression
		for _, item := range obj.Items {
			key, ok := literal(item.KeyExpr)
			if !ok {
				continue
			}
			switch {
			case key == "object_type":
				objectType = rw.text(item.ValueExpr)
			case key == "ids":
				ids = item.ValueExpr
			case cableSideTypes[key] != "":
				objectType, ids = fmt.Sprintf("%q", cableSideTypes[key]), item.ValueExpr
			}
		}
		if objectType != "" && ids != nil {
			// A literal list of IDs is written out termination by termination.
			if tuple, ok := ids.(*hclsyntax.TupleConsExpr); ok {
				var items []string
				for _, id := range tuple.Exprs {
					items = append(items, fmt.Sprintf("{ object_type = %s, object_id = %s }", objectType, rw.text(id)))
				}
				return listExpr(tuple, items)
			}
			return rawExpr(fmt.Sprintf("[for id in %s : { object_type = %s, object_id = id }]", rw.text(ids), objectType))
		}
	}
	side := strings.TrimSpace(string(expr.Bytes()))
	return rawExpr(fmt.Sprintf("[for id in (%s).ids : { object_type = (%s).object_type, object_id = id }]", side, side))
}

// singular is a plural attribute name's singular, by the rule the provider
// names reference sets with: tagged_vlans is tagged_vlan, ip_addresses
// ip_address.
func singular(name string) string {
	switch {
	case strings.HasSuffix(name, "sses"):
		return strings.TrimSuffix(name, "es")
	case strings.HasSuffix(name, "ies"):
		return strings.TrimSuffix(name, "ies") + "y"
	}
	return strings.TrimSuffix(name, "s")
}

func ordered(sb *hclsyntax.Block) []string {
	names := slices.Collect(maps.Keys(sb.Body.Attributes))
	sort.Slice(names, func(i, j int) bool {
		return sb.Body.Attributes[names[i]].SrcRange.Start.Byte < sb.Body.Attributes[names[j]].SrcRange.Start.Byte
	})
	return names
}

func blocksOf(sb *hclsyntax.Block, kind string) []*hclsyntax.Block {
	var out []*hclsyntax.Block
	for _, b := range sb.Body.Blocks {
		if b.Type == kind {
			out = append(out, b)
		}
	}
	return out
}

// literal is an expression's value when it is a literal string or number.
func literal(e hclsyntax.Expression) (string, bool) {
	if len(e.Variables()) > 0 {
		return "", false
	}
	v, diags := e.Value(nil)
	if diags.HasErrors() || !v.IsKnown() || v.IsNull() {
		return "", false
	}
	switch v.Type() {
	case cty.String:
		return v.AsString(), true
	case cty.Number:
		return v.AsBigFloat().Text('f', -1), true
	}
	return "", false
}

func literalTokens(a *hclwrite.Attribute) (string, bool) {
	if a == nil {
		return "", false
	}
	src := a.Expr().BuildTokens(nil).Bytes()
	e, diags := hclsyntax.ParseExpression(src, "", hcl.InitialPos)
	if diags.HasErrors() {
		return "", false
	}
	return literal(e)
}
