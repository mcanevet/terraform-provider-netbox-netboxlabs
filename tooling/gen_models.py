#!/usr/bin/env python3
"""
Write the provider model as Go values.

tooling/compile_ir.py writes the full compiled model to build/ir.json, for the
docs, fixtures and coverage tooling. This writes only the values the provider
and netbox-migrate read, as struct and map literals in internal/ir/models_gen.go,
which is committed. The Go file is not a JSON document and nothing embeds one.

Usage:
    python3 tooling/gen_models.py [build/ir.json]
"""

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_IN = ROOT / 'build' / 'ir.json'
DEFAULT_OUT = ROOT / 'internal' / 'ir' / 'models_gen.go'


class JNum(str):
    """A JSON number, kept as its original text so Go can use json.Number."""


def load(path):
    return json.loads(Path(path).read_text(), parse_int=JNum, parse_float=JNum)


def go_string(s):
    out = ['"']
    for ch in s:
        o = ord(ch)
        if ch == '\\':
            out.append('\\\\')
        elif ch == '"':
            out.append('\\"')
        elif ch == '\n':
            out.append('\\n')
        elif ch == '\r':
            out.append('\\r')
        elif ch == '\t':
            out.append('\\t')
        elif o < 0x20 or o == 0x7F or o in (0x2028, 0x2029):
            out.append(f'\\u{o:04x}')
        else:
            out.append(ch)
    out.append('"')
    return ''.join(out)


def go_any(v):
    """A value the JSON decoder would put in an any field, with UseNumber."""
    if v is None:
        return 'nil'
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, JNum):
        return f'json.Number({go_string(str(v))})'
    if isinstance(v, str):
        return go_string(v)
    if isinstance(v, list):
        if not v:
            return '[]any{}'
        return '[]any{\n' + ''.join(f'{go_any(x)},\n' for x in v) + '}'
    if isinstance(v, dict):
        if not v:
            return 'map[string]any{}'
        body = ''.join(f'{go_string(k)}: {go_any(val)},\n' for k, val in sorted(v.items(), key=lambda kv: kv[0]))
        return 'map[string]any{\n' + body + '}'
    raise TypeError(type(v))


def go_strings(v):
    if not v:
        return '[]string{}'
    return '[]string{\n' + ''.join(f'{go_string(s)},\n' for s in v) + '}'


def go_ints(v):
    if not v:
        return '[]int{}'
    return '[]int{\n' + ''.join(f'{int(n)},\n' for n in v) + '}'


def struct(typ, fields, pointer=False):
    """fields is a list of (Go name, expression) for the values that are set."""
    name = f'&{typ}' if pointer else typ
    if not fields:
        return f'{name}{{}}'
    body = ''.join(f'{n}: {expr},\n' for n, expr in fields)
    return f'{name}{{\n{body}}}'


def add(fields, name, expr):
    if expr is not None:
        fields.append((name, expr))


def string_field(value):
    if value:
        return go_string(value)
    return None


def bool_field(value):
    if value:
        return 'true'
    return None


def strings_field(value):
    """None and JSON null are a nil slice. An empty array is an empty slice."""
    if value is None:
        return None
    return go_strings(value)


def ints_field(value):
    if value is None:
        return None
    return go_ints(value)


def string_map(value):
    if value is None:
        return None
    if not value:
        return 'map[string]string{}'
    body = ''.join(f'{go_string(k)}: {go_string(v)},\n' for k, v in sorted(value.items()))
    return 'map[string]string{\n' + body + '}'


def string_slice_map(value, go_type):
    if value is None:
        return None
    if not value:
        return f'map[string]{go_type}{{}}'
    parts = []
    for k in sorted(value):
        parts.append(f'{go_string(k)}: {go_strings(value[k] or [])},\n')
    return f'map[string]{go_type}{{\n' + ''.join(parts) + '}'


def number_field(value):
    if value is None or value == '':
        return None
    return f'json.Number({go_string(str(value))})'


def int_ptr(value):
    if value is None:
        return None
    return f'int64ptr({int(value)})'


def enum(value):
    if not value:
        return None
    fields = []
    add(fields, 'Base', string_field(value.get('base')))
    if value.get('values') is not None:
        add(fields, 'Values', go_any(value['values']))
    add(fields, 'Exhaustive', bool_field(value.get('exhaustive')))
    add(fields, 'ValuesIn', string_slice_map(value.get('values_in'), '[]string'))
    return struct('Enum', fields, pointer=True)


def validators(value):
    if not value:
        return None
    fields = []
    add(fields, 'MinValue', number_field(value.get('min_value')))
    add(fields, 'MaxValue', number_field(value.get('max_value')))
    add(fields, 'MinLength', int_ptr(value.get('min_length')))
    add(fields, 'MaxLength', int_ptr(value.get('max_length')))
    add(fields, 'Patterns', strings_field(value.get('patterns')))
    add(fields, 'ForbiddenPatterns', strings_field(value.get('forbidden_patterns')))
    if value.get('exclude') is not None:
        add(fields, 'Exclude', go_any(value['exclude']))
    # server_only is not read.
    if not fields:
        return None
    return struct('Validators', fields)


def supplied(value):
    if value is None:
        return None
    parts = []
    for item in value:
        fields = []
        add(fields, 'Mechanism', string_field(item.get('mechanism')))
        add(fields, 'From', string_field(item.get('from')))
        add(fields, 'WrittenBy', strings_field(item.get('written_by')))
        add(fields, 'Overwrites', bool_field(item.get('overwrites')))
        add(fields, 'WhenSent', strings_field(item.get('when_sent')))
        parts.append(struct('Supplied', fields))
    if not parts:
        return '[]Supplied{}'
    return '[]Supplied{\n' + ''.join(p + ',\n' for p in parts) + '}'


def items(value):
    if value is None:
        return None
    parts = []
    for name in sorted(value):
        item = value[name] or {}
        fields = []
        add(fields, 'Kind', string_field(item.get('kind')))
        # Item target is not read.
        add(fields, 'Enum', enum(item.get('enum')))
        add(fields, 'Format', string_field(item.get('format')))
        parts.append(f'{go_string(name)}: {struct("Item", fields, pointer=True)},\n')
    if not parts:
        return 'map[string]*Item{}'
    return 'map[string]*Item{\n' + ''.join(parts) + '}'


def api_only(value):
    """The runtime only tests that the object is present, and reads on_write."""
    if not value:
        return None
    fields = []
    add(fields, 'OnWrite', string_field(value.get('on_write')))
    return struct('APIOnly', fields, pointer=True)


def polymorphic(value):
    if not value:
        return None
    fields = []
    add(fields, 'TypeField', string_field(value.get('type_field')))
    add(fields, 'IDField', string_field(value.get('id_field')))
    return struct('Polymorphic', fields, pointer=True)


def target(value):
    """Field target, as the JSON decoder left it: a string, or a list of them."""
    if value is None:
        return None
    if isinstance(value, str):
        return f'mustJSON({go_string(value)})'
    if isinstance(value, list) and all(isinstance(x, str) for x in value):
        return f'mustJSON({go_strings(value)})'
    raise TypeError(f'field target is {type(value).__name__}, want a string or a list of strings')


def field(value):
    fields = []
    add(fields, 'Attr', string_field(value.get('attr')))
    add(fields, 'API', string_field(value.get('api')))
    add(fields, 'Kind', string_field(value.get('kind')))
    add(fields, 'Format', string_field(value.get('format')))
    add(fields, 'Target', target(value.get('target')))
    add(fields, 'Enum', enum(value.get('enum')))
    add(fields, 'Required', bool_field(value.get('required')))
    add(fields, 'RequiredIn', strings_field(value.get('required_in')))
    add(fields, 'ReadOnly', bool_field(value.get('read_only')))
    add(fields, 'WritableIn', strings_field(value.get('writable_in')))
    add(fields, 'WriteOnly', bool_field(value.get('write_only')))
    add(fields, 'Clear', string_field(value.get('clear')))
    add(fields, 'ClearByVersion', string_map(value.get('clear_by_version')))
    add(fields, 'HasDefault', bool_field(value.get('has_default')))
    if 'default' in value and value['default'] is not None:
        add(fields, 'Default', go_any(value['default']))
    add(fields, 'DefaultFromConfig', bool_field(value.get('default_from_config')))
    add(fields, 'ClearedWithout', strings_field(value.get('cleared_without')))
    add(fields, 'Normalisation', strings_field(value.get('normalisation')))
    add(fields, 'Supplied', supplied(value.get('supplied')))
    add(fields, 'ServerFilled', bool_field(value.get('server_filled')))
    add(fields, 'ReadOnlyOnUpdate', bool_field(value.get('read_only_on_update')))
    add(fields, 'Items', items(value.get('items')))
    add(fields, 'Polymorphic', polymorphic(value.get('polymorphic')))
    add(fields, 'Validators', validators(value.get('validators')))
    add(fields, 'Description', string_field(value.get('description')))
    add(fields, 'Since', string_field(value.get('since')))
    add(fields, 'Until', string_field(value.get('until')))
    add(fields, 'APIOnly', api_only(value.get('api_only')))
    add(fields, 'AttachedBy', string_field(value.get('attached_by')))
    add(fields, 'Secret', bool_field(value.get('secret')))
    add(fields, 'ResponseOnly', bool_field(value.get('response_only')))
    add(fields, 'RefusedUnsetIn', strings_field(value.get('refused_unset_in')))
    add(fields, 'SetWith', string_field(value.get('set_with')))
    add(fields, 'SlugSource', string_field(value.get('slug_source')))
    return struct('Field', fields, pointer=True)


def filters(value):
    # A nil map means the data model does not say what the list filters by,
    # which is not the same as a list that filters by nothing.
    if value is None:
        return None
    parts = []
    for name in sorted(value):
        spec = value[name] or {}
        fields = []
        add(fields, 'Lookups', strings_field(spec.get('lookups')))
        add(fields, 'Versions', strings_field(spec.get('versions')))
        parts.append(f'{go_string(name)}: {struct("Filter", fields, pointer=True)},\n')
    if not parts:
        return 'map[string]*Filter{}'
    return 'map[string]*Filter{\n' + ''.join(parts) + '}'


def allocator(value):
    if not value:
        return None
    fields = []
    add(fields, 'Allocates', string_field(value.get('allocates')))
    add(fields, 'Inherits', strings_field(value.get('inherits')))
    sources = []
    for source in value.get('sources') or []:
        sfields = []
        add(sfields, 'Attr', string_field(source.get('attr')))
        add(sfields, 'Target', string_field(source.get('target')))
        add(sfields, 'Path', string_field(source.get('path')))
        add(sfields, 'Description', string_field(source.get('description')))
        sources.append(struct('AllocSource', sfields, pointer=True))
    if value.get('sources') is not None:
        body = ''.join(s + ',\n' for s in sources) if sources else ''
        add(fields, 'Sources', '[]*AllocSource{}' if not sources else '[]*AllocSource{\n' + body + '}')
    options = []
    for option in value.get('options') or []:
        ofields = []
        add(ofields, 'Attr', string_field(option.get('attr')))
        add(ofields, 'Kind', string_field(option.get('kind')))
        add(ofields, 'Required', bool_field(option.get('required')))
        add(ofields, 'Description', string_field(option.get('description')))
        options.append(struct('AllocOption', ofields, pointer=True))
    if value.get('options') is not None:
        body = ''.join(o + ',\n' for o in options) if options else ''
        add(fields, 'Options', '[]*AllocOption{}' if not options else '[]*AllocOption{\n' + body + '}')
    if value.get('exhausted_status'):
        add(fields, 'ExhaustedStatus', str(int(value['exhausted_status'])))
    add(fields, 'RetryOnStatus', ints_field(value.get('retry_on_status')))
    add(fields, 'Description', string_field(value.get('description')))
    return struct('Allocator', fields, pointer=True)


def model_func(name, value):
    if not name.isidentifier():
        raise SystemExit(f'{name} is not a Go identifier')
    fields = []
    add(fields, 'TypeName', string_field(value.get('type_name')))
    add(fields, 'Description', string_field(value.get('description')))
    add(fields, 'Endpoint', string_field(value.get('endpoint')))
    add(fields, 'Resource', bool_field(value.get('resource')))
    add(fields, 'ManagedIn', strings_field(value.get('managed_in')))
    add(fields, 'DataSource', bool_field(value.get('data_source')))
    add(fields, 'ListName', string_field(value.get('list_name')))
    add(fields, 'Since', string_field(value.get('since')))
    add(fields, 'Until', string_field(value.get('until')))
    add(fields, 'NaturalKey', strings_field(value.get('natural_key')))
    add(fields, 'UniqueFields', strings_field(value.get('unique_fields')))
    add(fields, 'Immutable', strings_field(value.get('immutable')))
    add(fields, 'DocsURL', string_field(value.get('docs_url')))
    parts = []
    for fname in sorted(value.get('fields') or {}):
        parts.append(f'{go_string(fname)}: {field(value["fields"][fname])},\n')
    add(fields, 'Fields', 'map[string]*Field{\n' + ''.join(parts) + '}')
    add(fields, 'AllocateFrom', allocator(value.get('allocate_from')))
    add(fields, 'Filters', filters(value.get('filters')))
    add(fields, 'FiltersExtensibleBy', string_field(value.get('filters_extensible_by')))
    return (
        f'func model{name}() *Model {{\n'
        f'return {struct("Model", fields, pointer=True)}\n'
        f'}}\n'
    )


def attachments(value):
    parts = []
    for att in value or []:
        fields = []
        add(fields, 'TypeName', string_field(att.get('type_name')))
        add(fields, 'Model', string_field(att.get('model')))
        add(fields, 'Field', string_field(att.get('field')))
        add(fields, 'ParentAttr', string_field(att.get('parent_attr')))
        add(fields, 'Description', string_field(att.get('description')))
        parts.append(struct('Attachment', fields, pointer=True))
    if not parts:
        return 'nil'
    return '[]*Attachment{\n' + ''.join(p + ',\n' for p in parts) + '}'


def render(doc):
    names = sorted(doc['models'])
    calls = ''.join(f'\t\t{go_string(name)}: model{name}(),\n' for name in names)
    versions = go_strings(doc.get('netbox_versions') or [])
    body = f'''// Code generated by tooling/gen_models.py; DO NOT EDIT.

package ir

import (
	"encoding/json"
	"sort"
)

func int64ptr(n int64) *int64 {{ return &n }}

// mustJSON is the encoding of a field target. The runtime reads it back with
// json.Unmarshal, which is how a reference's model is recovered.
func mustJSON(v any) json.RawMessage {{
	b, err := json.Marshal(v)
	if err != nil {{
		panic(err)
	}}
	return b
}}

func generated() *IR {{
	doc := &IR{{
		NetBoxVersions: {versions},
		Models: map[string]*Model{{
{calls}\t\t}},
		Attachments: {attachments(doc.get("attachments"))},
	}}
	for name, m := range doc.Models {{
		m.Name = name
		for fname, f := range m.Fields {{
			f.Name = fname
			m.Ordered = append(m.Ordered, f)
		}}
		sort.Slice(m.Ordered, func(i, j int) bool {{ return m.Ordered[i].Attr < m.Ordered[j].Attr }})
	}}
	return doc
}}

'''
    return body + '\n'.join(model_func(name, doc['models'][name]) for name in names)


def write_from_json(src, dest=DEFAULT_OUT):
    text = render(load(src))
    dest = Path(dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(text)
    subprocess.run(['gofmt', '-w', str(dest)], check=True)
    print(f'wrote {dest} ({dest.stat().st_size / 1024:.0f} KiB, {text.count(chr(10))} lines before gofmt)')


def main(argv=None):
    args = list(sys.argv[1:] if argv is None else argv)
    src = Path(args[0]) if args else DEFAULT_IN
    if not src.is_file():
        raise SystemExit(f'{src} does not exist; compile the model first')
    write_from_json(src)
    return 0


if __name__ == '__main__':
    sys.exit(main())
