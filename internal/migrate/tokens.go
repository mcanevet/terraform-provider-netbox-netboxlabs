package migrate

import (
	"fmt"
	"maps"
	"regexp"
	"slices"
	"strconv"
	"strings"

	"github.com/hashicorp/hcl/v2"
	"github.com/hashicorp/hcl/v2/hclsyntax"
	"github.com/hashicorp/hcl/v2/hclwrite"
	"github.com/zclconf/go-cty/cty"
)

func tok(t hclsyntax.TokenType, s string) *hclwrite.Token {
	return &hclwrite.Token{Type: t, Bytes: []byte(s)}
}

func ident(s string) *hclwrite.Token { return tok(hclsyntax.TokenIdent, s) }

func wrap(fn string, expr hclwrite.Tokens) hclwrite.Tokens {
	out := hclwrite.Tokens{ident(fn), tok(hclsyntax.TokenOParen, "(")}
	out = append(out, expr...)
	return append(out, tok(hclsyntax.TokenCParen, ")"))
}

func list(expr hclwrite.Tokens) hclwrite.Tokens { return listOf([]hclwrite.Tokens{expr}) }

func listOf(items []hclwrite.Tokens) hclwrite.Tokens {
	out := hclwrite.Tokens{tok(hclsyntax.TokenOBrack, "[")}
	for i, item := range items {
		if i > 0 {
			out = append(out, tok(hclsyntax.TokenComma, ","))
		}
		out = append(out, item...)
	}
	return append(out, tok(hclsyntax.TokenCBrack, "]"))
}

func object(keys []string, values map[string]hclwrite.Tokens) hclwrite.Tokens {
	out := hclwrite.Tokens{tok(hclsyntax.TokenOBrace, "{"), tok(hclsyntax.TokenNewline, "\n")}
	for _, k := range keys {
		out = append(out, ident(k), tok(hclsyntax.TokenEqual, "="))
		out = append(out, values[k]...)
		out = append(out, tok(hclsyntax.TokenNewline, "\n"))
	}
	return append(out, tok(hclsyntax.TokenCBrace, "}"))
}

// objectTokens is a nested block's attributes as an object expression.
func objectTokens(body *hclwrite.Body) hclwrite.Tokens {
	values := map[string]hclwrite.Tokens{}
	for name, a := range body.Attributes() {
		values[name] = a.Expr().BuildTokens(nil)
	}
	return object(slices.Sorted(maps.Keys(values)), values)
}

func comment(lines ...string) hclwrite.Tokens {
	var out hclwrite.Tokens
	for _, l := range lines {
		out = append(out, tok(hclsyntax.TokenComment, strings.TrimRight("# "+l, " ")+"\n"))
	}
	return out
}

// commentAttribute replaces an attribute with a comment that keeps its value.
func commentAttribute(body *hclwrite.Body, name string, expr hclwrite.Tokens, why string) {
	body.RemoveAttribute(name)
	value := strings.Split(strings.TrimSpace(string(expr.Bytes())), "\n")
	lines := []string{fmt.Sprintf("netbox-migrate: %s: %s", name, why), name + " = " + value[0]}
	lines = append(lines, value[1:]...)
	body.AppendUnstructuredTokens(comment(lines...))
}

// The community provider's getSlug: special characters dropped, runs of
// whitespace and dashes made one dash, dashes trimmed, lower-cased.
var (
	slugSpecial = regexp.MustCompile(`[^\w\s-]`)
	slugRuns    = regexp.MustCompile(`[\s-]+`)
)

func slugOf(name string) string {
	s := slugRuns.ReplaceAllString(slugSpecial.ReplaceAllString(name, ""), "-")
	return strings.ToLower(strings.Trim(s, "-"))
}

// slugTokens is the slug the community provider would have made from an
// attribute: the value for a literal, otherwise the same steps in HCL.
func slugTokens(e hclsyntax.Expression, expr hclwrite.Tokens) hclwrite.Tokens {
	if v, ok := literal(e); ok {
		return hclwrite.TokensForValue(cty.StringVal(slugOf(v)))
	}
	src := fmt.Sprintf(`slug = lower(trim(replace(replace(%s, "/[^\\w\\s-]/", ""), "/[\\s-]+/", "-"), "-"))`, expr.Bytes())
	f, diags := hclwrite.ParseConfig([]byte(src+"\n"), "", hcl.InitialPos)
	if diags.HasErrors() {
		return expr
	}
	return f.Body().GetAttribute("slug").Expr().BuildTokens(nil)
}

// objects gathers values written into a nested object, allocate_from.prefix,
// or into a list of one object, rear_ports[0].rear_port.
type objects struct {
	roots  []string
	inList map[string]bool
	values map[string]map[string]hclwrite.Tokens
}

func newObjects() *objects {
	return &objects{inList: map[string]bool{}, values: map[string]map[string]hclwrite.Tokens{}}
}

var pathRE = regexp.MustCompile(`^([a-z0-9_]+)(\[0\])?\.([a-z0-9_]+)$`)

func (o *objects) set(path string, expr hclwrite.Tokens) {
	m := pathRE.FindStringSubmatch(path)
	if m == nil {
		return
	}
	root := m[1]
	if o.values[root] == nil {
		o.roots = append(o.roots, root)
		o.values[root] = map[string]hclwrite.Tokens{}
	}
	o.inList[root] = m[2] != ""
	o.values[root][m[3]] = expr
}

// defaults fills values the configuration did not give, for objects it
// writes into.
func (o *objects) defaults(d map[string]any) {
	for path, v := range d {
		m := pathRE.FindStringSubmatch(path)
		if m == nil || o.values[m[1]] == nil {
			continue
		}
		if _, set := o.values[m[1]][m[3]]; !set {
			o.values[m[1]][m[3]] = hclwrite.Tokens{tok(hclsyntax.TokenNumberLit, fmt.Sprint(v))}
		}
	}
}

func (o *objects) write(body *hclwrite.Body) {
	for _, root := range o.roots {
		obj := object(slices.Sorted(maps.Keys(o.values[root])), o.values[root])
		if o.inList[root] {
			obj = list(obj)
		}
		body.SetAttributeRaw(root, obj)
	}
}

// filters gathers a list data source's filters, each a list of values.
type filters struct {
	keys   []string
	values map[string][]hclwrite.Tokens
}

func newFilters() *filters { return &filters{values: map[string][]hclwrite.Tokens{}} }

func (f *filters) add(key string, value hclwrite.Tokens) {
	if _, ok := f.values[key]; !ok {
		f.keys = append(f.keys, key)
	}
	f.values[key] = append(f.values[key], value)
}

// customFields turns a literal map of custom field values into cf_ filters.
func (f *filters) customFields(e hclsyntax.Expression) bool {
	obj, ok := e.(*hclsyntax.ObjectConsExpr)
	if !ok {
		return false
	}
	for _, item := range obj.Items {
		k, ok := literal(item.KeyExpr)
		if !ok {
			return false
		}
		v, ok := literal(item.ValueExpr)
		if !ok {
			return false
		}
		f.add("cf_"+k, hclwrite.Tokens{tok(hclsyntax.TokenOQuote, `"`), tok(hclsyntax.TokenQuotedLit, v), tok(hclsyntax.TokenCQuote, `"`)})
	}
	return true
}

// writeAt writes the filters where anchor already stands, so a rewritten
// filters attribute keeps its place in the block. An empty anchor appends.
func (f *filters) writeAt(body *hclwrite.Body, anchor string) {
	if len(f.keys) == 0 {
		if anchor != "" {
			body.RemoveAttribute(anchor)
		}
		return
	}
	values := map[string]hclwrite.Tokens{}
	for _, k := range f.keys {
		values[k] = listOf(f.values[k])
	}
	expr := object(f.keys, values)
	if anchor != "" && body.GetAttribute(anchor) != nil {
		body.SetAttributeRaw(anchor, expr)
		if anchor != "filters" {
			body.RenameAttribute(anchor, "filters")
		}
		return
	}
	body.SetAttributeRaw("filters", expr)
}

// pos is where a reference is written, which may be another file than the
// block it refers to.
type pos struct {
	file string
	line int
}

// pair records which parsed block each block of a file is, before the
// rewrite removes or relabels any.
func pair(body *hclwrite.Body, sb *hclsyntax.Body, into map[*hclwrite.Block]*hclsyntax.Block) {
	for i, b := range body.Blocks() {
		if i < len(sb.Blocks) {
			into[b] = sb.Blocks[i]
			pair(b.Body(), sb.Blocks[i].Body, into)
		}
	}
}

// references rewrites every reference to a planned block in a body and the
// blocks nested in it: the type, the attribute, and for a single lookup that
// now goes through a list data source, one() around the results. An
// attribute the rewrite added or renamed has no source line, so its notes
// take the enclosing block's.
func (rw *Rewriter) references(body *hclwrite.Body, sb *hclsyntax.Body, syntax map[*hclwrite.Block]*hclsyntax.Block, at pos, plans map[string]*plan, self *plan, locals map[string]localValue, res *Result) {
	for name, a := range body.Attributes() {
		here := at
		if sb != nil {
			if sa, ok := sb.Attributes[name]; ok {
				here.line = sa.SrcRange.Start.Line
			}
		}
		toks := a.Expr().BuildTokens(nil)
		if out, changed := rw.rewriteTokens(toks, plans, here, self, locals, res); changed {
			body.SetAttributeRaw(name, out)
		}
	}
	for _, nb := range body.Blocks() {
		if nb.Type() == "moved" || nb.Type() == "import" || nb.Type() == "removed" {
			continue
		}
		var nsb *hclsyntax.Body
		inner := at
		if s := syntax[nb]; s != nil {
			nsb, inner.line = s.Body, s.TypeRange.Start.Line
		}
		// self refers to the resource or data source a nested block belongs to,
		// as in a postcondition, a provisioner or a connection.
		innerSelf := self
		if nb.Type() == "resource" || nb.Type() == "data" {
			labels := nb.Labels()
			if len(labels) == 2 {
				if p := plans[nb.Type()+"."+labels[0]+"."+labels[1]]; p != nil && p.target != "" {
					innerSelf = p
				}
			}
		}
		rw.references(nb.Body(), nsb, syntax, inner, plans, innerSelf, locals, res)
	}
}

// noteAt records a note about a reference to p, at the reference.
func (rw *Rewriter) noteAt(res *Result, at pos, p *plan, format string, args ...any) {
	res.Notes = append(res.Notes, Note{File: at.file, Line: at.line, Address: p.address(), Message: fmt.Sprintf(format, args...)})
}

// noEquivalent explains a reference to an attribute with no equivalent,
// with the reason the mapping drops it, if it does. A dropped attribute
// whose name this provider also uses still validates, so the note says so.
func (rw *Rewriter) noEquivalent(p *plan, attr string, attrs map[string]Attr) string {
	msg := fmt.Sprintf("a reference to %s has no equivalent", attr)
	if r, ok := rw.resolve(p, attr, attrs); ok && r.Drop != "" {
		if _, same := attrs[attr]; same {
			msg += fmt.Sprintf(", and this provider's %s is a different attribute", attr)
		}
		msg += ": " + r.Drop
	}
	return msg
}

func (rw *Rewriter) rewriteTokens(toks hclwrite.Tokens, plans map[string]*plan, at pos, self *plan, locals map[string]localValue, res *Result) (hclwrite.Tokens, bool) {
	var out hclwrite.Tokens
	changed := false
	isIdent := func(i int) bool { return i < len(toks) && toks[i].Type == hclsyntax.TokenIdent }
	isDot := func(i int) bool { return i < len(toks) && toks[i].Type == hclsyntax.TokenDot }
	for i := 0; i < len(toks); i++ {
		t := toks[i]
		if t.Type != hclsyntax.TokenIdent || (i > 0 && isDot(i-1)) {
			out = append(out, t)
			continue
		}
		if string(t.Bytes) == "self" && self != nil && isDot(i+1) && isIdent(i+2) {
			tail, consumed := rw.attrTail(self, string(toks[i+2].Bytes), toks, i+3, res, at)
			out = append(out, ident("self"))
			out = append(out, tail...)
			i = consumed - 1
			changed = true
			continue
		}
		if string(t.Bytes) == "local" && isDot(i+1) && isIdent(i+2) {
			if tail, consumed, ok := rw.localTail(string(toks[i+2].Bytes), toks, i+3, locals, res, at); ok {
				out = append(out, toks[i:i+3]...)
				out = append(out, tail...)
				i = consumed - 1
				changed = true
				continue
			}
		}
		kind, typeAt := "resource", i
		if string(t.Bytes) == "data" {
			if !isDot(i+1) || !isIdent(i+2) {
				out = append(out, t)
				continue
			}
			kind, typeAt = "data", i+2
		}
		if !isDot(typeAt+1) || !isIdent(typeAt+2) {
			out = append(out, t)
			continue
		}
		p := plans[kind+"."+string(toks[typeAt].Bytes)+"."+string(toks[typeAt+2].Bytes)]
		if p == nil || p.target == "" {
			out = append(out, t)
			continue
		}
		after := skipIndex(toks, typeAt+3)
		index := toks[typeAt+3 : after]
		attr, end := "", after
		if isDot(after) && isIdent(after+1) {
			attr, end = string(toks[after+1].Bytes), after+2
		}
		replacement, consumed := rw.reference(p, index, attr, toks, end, res, at)
		out = append(out, replacement...)
		i = consumed - 1
		changed = true
	}
	return out, changed
}

// reference is the rewritten reference to one planned block, and the index
// of the first token after what it replaced.
func (rw *Rewriter) reference(p *plan, index hclwrite.Tokens, attr string, toks hclwrite.Tokens, end int, res *Result, at pos) (hclwrite.Tokens, int) {
	var root hclwrite.Tokens
	if p.kind == "data" {
		root = hclwrite.Tokens{ident("data"), tok(hclsyntax.TokenDot, ".")}
	}
	typeName := p.target
	if p.via != "" {
		typeName = p.via
	}
	root = append(root, ident(typeName), tok(hclsyntax.TokenDot, "."), ident(p.name))
	root = append(root, index...)
	if attr == "" {
		return root, end
	}
	if p.via != "" {
		root = append(root, tok(hclsyntax.TokenDot, "."), ident("results"))
		root = wrap("one", root)
	}
	tail, end := rw.attrTail(p, attr, toks, end, res, at)
	return append(root, tail...), end
}

// attrTail is the rewritten ".attribute" that follows a reference to p,
// consuming indexes and, for one item of a list, the item's attribute.
func (rw *Rewriter) attrTail(p *plan, attr string, toks hclwrite.Tokens, end int, res *Result, at pos) (hclwrite.Tokens, int) {
	if p.plural && p.via == "" && p.typ != nil && attr == p.typ.Results {
		out := pathTokens("results")
		next := skipIndex(toks, end)
		out = append(out, toks[end:next]...)
		if next+1 < len(toks) && toks[next].Type == hclsyntax.TokenDot && toks[next+1].Type == hclsyntax.TokenIdent {
			item := string(toks[next+1].Bytes)
			path, ok := rw.itemPath(p, item)
			if !ok {
				rw.noteAt(res, at, p, "a reference to %s in %s has no equivalent", item, attr)
				path = item
			}
			return append(out, pathTokens(path)...), next + 2
		}
		return out, next
	}
	attrs := rw.ours.Resources[p.target]
	if p.kind == "data" {
		attrs = rw.ours.DataSources[p.target]
	}
	path, ok := rw.attrPath(p, attr, attrs, nil)
	if !ok {
		rw.noteAt(res, at, p, "%s", rw.noEquivalent(p, attr, attrs))
		path = attr
	}
	return pathTokens(path), end
}

// localTail rewrites the attribute read on a local that holds a migrated
// object. The returned tokens replace everything after local.<name>.
func (rw *Rewriter) localTail(name string, toks hclwrite.Tokens, from int, locals map[string]localValue, res *Result, at pos) (hclwrite.Tokens, int, bool) {
	v, ok := locals[name]
	if !ok {
		return nil, 0, false
	}
	indexed := skipIndex(toks, from)
	if indexed >= len(toks) || toks[indexed].Type != hclsyntax.TokenDot || indexed+1 >= len(toks) || toks[indexed+1].Type != hclsyntax.TokenIdent {
		return nil, 0, false
	}
	attr := string(toks[indexed+1].Bytes)
	end := indexed + 2
	item := v.item || (v.list && indexed > from)
	var out hclwrite.Tokens
	out = append(out, toks[from:indexed]...)
	if item {
		path, ok := rw.itemPath(v.p, attr)
		if !ok {
			rw.noteAt(res, at, v.p, "a reference to %s has no equivalent", attr)
			return nil, 0, false
		}
		if path == attr {
			return nil, 0, false
		}
		return append(out, pathTokens(path)...), end, true
	}
	if v.p.plural && v.p.via == "" && v.p.typ != nil && attr == v.p.typ.Results {
		tail, consumed := rw.attrTail(v.p, attr, toks, end, res, at)
		return append(out, tail...), consumed, true
	}
	attrs := rw.ours.Resources[v.p.target]
	if v.p.kind == "data" {
		attrs = rw.ours.DataSources[v.p.target]
	}
	path, ok := rw.attrPath(v.p, attr, attrs, nil)
	if !ok {
		rw.noteAt(res, at, v.p, "%s", rw.noEquivalent(v.p, attr, attrs))
		return nil, 0, false
	}
	if path == attr {
		return nil, 0, false
	}
	return append(out, pathTokens(path)...), end, true
}

// readablePath is the path a rule reads, when the rule renames or nests the
// attribute and its value keeps its shape. A rule that drops the attribute,
// or rewrites each item, has no such path.
func readablePath(r Rule, attrs map[string]Attr) (string, bool) {
	if r.To == "" || r.Drop != "" || r.For != "" || r.Terminations || r.List {
		return "", false
	}
	if _, ok := attrs[r.Root()]; !ok {
		return "", false
	}
	return r.To, true
}

// attrPath is where an attribute a reference reads lives now. A data source
// read falls back to the resource's mapping: the two expose the same object,
// and the data source's own rules cover its lookups rather than its reads.
func (rw *Rewriter) attrPath(p *plan, attr string, attrs map[string]Attr, extra map[string]Rule) (string, bool) {
	if r, ok := extra[attr]; ok {
		return readablePath(r, attrs)
	}
	if r, ok := rw.resolve(p, attr, attrs); ok {
		if path, ok := readablePath(r, attrs); ok {
			return path, true
		}
		if r.Drop != "" || r.For != "" || r.Terminations || r.List {
			return "", false
		}
	}
	if p.kind == "data" {
		if res := rw.m.Resources[p.source]; res != nil {
			if r, ok := res.Attributes[attr]; ok {
				return readablePath(r, attrs)
			}
		}
	}
	return "", false
}

// itemPath maps an attribute of one of a plural data source's results.
func (rw *Rewriter) itemPath(p *plan, attr string) (string, bool) {
	item := rw.ours.DataSources[rw.singleOf[p.target]]
	if p.typ == nil {
		return "", false
	}
	if r, ok := p.typ.ItemAttributes[attr]; ok {
		return r.To, r.Drop == ""
	}
	ip := &plan{typ: rw.m.Resources[p.typ.Item]}
	r, ok := rw.resolve(ip, attr, item)
	if !ok || r.Drop != "" || r.List || r.Root() != r.To {
		return "", false
	}
	if _, ok := item[r.To]; !ok {
		return "", false
	}
	return r.To, true
}

// pathTokens is ".a", ".a.b" or ".a[0].b".
func pathTokens(path string) hclwrite.Tokens {
	var out hclwrite.Tokens
	for _, part := range strings.Split(path, ".") {
		name, idx, hasIdx := strings.Cut(part, "[")
		out = append(out, tok(hclsyntax.TokenDot, "."), ident(name))
		if hasIdx {
			n, _ := strconv.Atoi(strings.TrimSuffix(idx, "]"))
			out = append(out, tok(hclsyntax.TokenOBrack, "["), tok(hclsyntax.TokenNumberLit, strconv.Itoa(n)), tok(hclsyntax.TokenCBrack, "]"))
		}
	}
	return out
}

// skipIndex passes over [..] indexes and .* splats.
func skipIndex(toks hclwrite.Tokens, i int) int {
	for i < len(toks) {
		switch {
		case toks[i].Type == hclsyntax.TokenOBrack:
			depth := 0
			for ; i < len(toks); i++ {
				if toks[i].Type == hclsyntax.TokenOBrack {
					depth++
				} else if toks[i].Type == hclsyntax.TokenCBrack {
					depth--
					if depth == 0 {
						i++
						break
					}
				}
			}
		case toks[i].Type == hclsyntax.TokenDot && i+1 < len(toks) && toks[i+1].Type == hclsyntax.TokenStar:
			i += 2
		default:
			return i
		}
	}
	return i
}
