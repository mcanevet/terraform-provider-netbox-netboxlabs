#!/usr/bin/env python3
"""
Record a fixture factory building every model, and render each recording as a
Terraform configuration.

The factory knows how to build the least object NetBox accepts for a model,
including every object it depends on: a device needs a site, a device type and
a role, and a cable needs two interfaces to join. This runs it against a live
NetBox, records every write it makes, deletes everything again, and turns each
recording into HCL in which dependencies are resources and their IDs are
references. The same configuration drives the model's acceptance test and its
documentation example, so examples are exercised on every test run.

It also records the factory's fullest write of each model, which sets every
optional field NetBox takes together, into fullest/, for the tests that remove
those fields again and require NetBox to clear them.

Strings the factory synthesises start with "zzconformance"; the test harness
replaces that prefix per run so tests never collide on unique names.

The factory is NetBox Labs tooling, found on the path in NETBOX_FIXTURE_FACTORY;
the data models are read from NETBOX_DATA_MODELS.

Usage (with testing/netbox.sh up already run):
    python3 tooling/fixtures.py                     # every resource in the IR
    python3 tooling/fixtures.py NetBoxSite NetBoxDevice
"""

import argparse
import json
import os
import subprocess
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
MODELS_ROOT = Path(os.environ.get('NETBOX_DATA_MODELS', ''))
if os.environ.get('NETBOX_FIXTURE_FACTORY'):
    sys.path.insert(0, os.environ['NETBOX_FIXTURE_FACTORY'])

try:
    from conformance import endpoint_to_path
    from conformance_writes import Factory, Unbuildable
except ImportError as missing:
    raise SystemExit(f'set NETBOX_FIXTURE_FACTORY to the directory holding the fixture factory ({missing})')

IR_PATH = ROOT / 'build' / 'ir.json'
OUT = ROOT / 'internal' / 'provider' / 'testdata'
JOURNAL = ROOT / 'build' / 'fixtures-journal'


class Recording(Factory):
    """A Factory that remembers every successful write, payload included."""

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.log = []

    def post(self, path, payload):
        status, body = super().post(path, payload)
        if status in (200, 201) and isinstance(body, dict) and 'id' in body:
            self.log.append({'path': path, 'payload': dict(payload), 'id': body['id']})
        return status, body


class Expr(str):
    """An HCL expression, emitted without quoting."""


def load_env():
    env = {}
    for line in (ROOT / 'testing' / '.env').read_text().splitlines():
        if '=' in line:
            key, _, value = line.partition('=')
            env[key.strip()] = value.strip()
    return env


def hcl_string(s):
    # JSON string escapes are valid HCL; template sequences are not literal.
    return json.dumps(s).replace('${', '$${').replace('%{', '%%{')


def hcl_key(k):
    return k if k.replace('_', '').isalnum() and not k[0].isdigit() else hcl_string(k)


def hcl(value, indent=1):
    pad = '  ' * indent
    if isinstance(value, Expr):
        return str(value)
    if value is None:
        return 'null'
    if isinstance(value, bool):
        return 'true' if value else 'false'
    if isinstance(value, (int, float)):
        return json.dumps(value)
    if isinstance(value, str):
        return hcl_string(value)
    if isinstance(value, list):
        return '[' + ', '.join(hcl(v, indent) for v in value) + ']'
    if isinstance(value, dict):
        if not value:
            return '{}'
        inner = '\n'.join(f'{pad}  {hcl_key(k)} = {hcl(v, indent + 1)}' for k, v in value.items())
        return '{\n' + inner + '\n' + pad + '}'
    raise TypeError(f'cannot render {type(value).__name__}')


def version_key(v):
    return tuple(int(p) for p in v.split('.'))


class Renderer:
    def __init__(self, ir, schema, version):
        self.ir = ir['models']
        self.version = version_key(version)
        # Fields the factory sent that this NetBox version does not have,
        # which NetBox ignored: a fixture keeps to its version's fields.
        self.off_version = []
        self.by_path = {
            endpoint_to_path(m['endpoint']): name
            for name, m in schema['models'].items()
            if m.get('endpoint')
        }
        self.by_content_type = {
            m['content_type']: name for name, m in schema['models'].items() if m.get('content_type')
        }

    def render(self, steps):
        labels = {}
        blocks = []
        unresolved = []
        unknown = []
        for i, step in enumerate(steps):
            model_name = self.by_path[step['path']]
            model = self.ir[model_name]
            label = 'subject' if i == len(steps) - 1 else f'dep_{i + 1}'
            ref = f"netbox_{model['type_name']}.{label}"
            labels[(model_name, step['id'])] = ref

            by_wire = {f['api']: f for f in model['fields'].values()}
            id_fields = {
                f['polymorphic']['id_field']: f['polymorphic']['type_field']
                for f in model['fields'].values()
                if f.get('polymorphic')
            }

            def resolve(target_model, value):
                key = (target_model, value)
                if key in labels:
                    return Expr(labels[key] + '.id')
                unresolved.append(f'{ref}: {target_model} id {value}')
                return value

            def resolve_json(value, writes):
                if isinstance(value, list):
                    return [resolve_json(v, writes) for v in value]
                if isinstance(value, dict):
                    out = {}
                    type_key = next((k for k in value if k.endswith('_type')), None)
                    for k, v in value.items():
                        if type_key and k == type_key[: -len('_type')] + '_id' and isinstance(v, int):
                            target = self.by_content_type.get(value[type_key])
                            out[k] = resolve(target, v) if target else v
                        else:
                            out[k] = resolve_json(v, writes)
                    return out
                if isinstance(value, int) and not isinstance(value, bool) and writes:
                    return resolve(writes, value)
                return value

            attrs = []
            payload = step['payload']
            for wire, value in payload.items():
                field = by_wire.get(wire)
                if field is None:
                    unknown.append(f'{ref}: {wire}')
                    continue
                if version_key(field['since']) > self.version or (field['until'] and version_key(field['until']) < self.version):
                    self.off_version.append(f'{ref}: {wire}')
                    continue
                kind = field['kind']
                if kind == 'ref' and isinstance(value, (int, dict)):
                    v = value.get('id') if isinstance(value, dict) else value
                    rendered = resolve(field['target'], v)
                elif kind == 'ref_set' and isinstance(value, list):
                    rendered = [resolve(field['target'], v.get('id') if isinstance(v, dict) else v) for v in value]
                elif kind == 'tag_names' and isinstance(value, list):
                    rendered = []
                    for v in value:
                        if isinstance(v, dict) and 'name' in v:
                            rendered.append(v['name'])
                            continue
                        tag = resolve(field['target'], v.get('id') if isinstance(v, dict) else v)
                        rendered.append(Expr(tag[: -len('.id')] + '.name') if isinstance(tag, Expr) else tag)
                elif isinstance(value, int) and not isinstance(value, bool) and (
                    wire in id_fields or (wire.endswith('_id') and wire[: -len('_id')] + '_type' in payload)
                ):
                    # A content type and an object ID side by side name one
                    # object, whether or not the data model records the pair
                    # as a generic foreign key.
                    type_wire = id_fields.get(wire) or wire[: -len('_id')] + '_type'
                    target = self.by_content_type.get(payload.get(type_wire))
                    rendered = resolve(target, value) if target else value
                elif kind == 'object_list' and isinstance(value, list):
                    items = field.get('items') or {}
                    rendered = []
                    for member in value:
                        resolved = resolve_json(member, None)
                        for name, item in items.items():
                            v = member.get(name)
                            if item['kind'] == 'ref' and isinstance(v, (int, dict)):
                                resolved[name] = resolve(item['target'], v.get('id') if isinstance(v, dict) else v)
                        rendered.append(resolved)
                elif kind == 'json':
                    writes = (field.get('api_only') or {}).get('writes')
                    rendered = Expr('jsonencode(' + hcl(resolve_json(value, writes)) + ')')
                else:
                    rendered = value
                attrs.append((field['attr'], rendered))

            body = '\n'.join(f'  {name} = {hcl(v)}' for name, v in sorted(attrs))
            blocks.append(f'resource "netbox_{model["type_name"]}" "{label}" {{\n{body}\n}}')
        return '\n\n'.join(blocks) + '\n', unresolved, unknown


def record(factory, model_name, include=()):
    factory.log = []
    try:
        path, payload = factory.payload_for(model_name, include=include, left_out={} if include else None)
        status, body = factory.post(path, payload)
        if status not in (200, 201):
            return None, f'POST returned {status}: {json.dumps(body)[:300] if body else ""}'
        return list(factory.log), None
    except Unbuildable as exc:
        return None, str(exc)
    finally:
        factory.teardown()


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[1])
    parser.add_argument('models', nargs='*')
    args = parser.parse_args(argv)

    env = load_env()
    version = env['NETBOX_VERSION']
    schema = yaml.safe_load(
        (MODELS_ROOT / version / f'{version}.yaml').read_text()
    )
    if not IR_PATH.is_file():
        raise SystemExit('build/ir.json does not exist. Run make ir, which needs NETBOX_DATA_MODELS.')
    ir = json.loads(IR_PATH.read_text())
    renderer = Renderer(ir, schema, version)

    JOURNAL.parent.mkdir(parents=True, exist_ok=True)
    factory = Recording(env['NETBOX_SERVER_URL'], env['NETBOX_API_TOKEN'], schema, journal=JOURNAL)

    names = args.models or sorted(n for n, m in ir['models'].items() if m['resource'])
    # One set of fixtures per minor series: what the least object is, and
    # which models exist, changes between series.
    out = OUT / '.'.join(version.split('.')[:2])
    report_path = out / 'fixtures.json'
    report = json.loads(report_path.read_text()) if report_path.exists() and args.models else {}
    (out / 'configs').mkdir(parents=True, exist_ok=True)
    (out / 'fullest').mkdir(parents=True, exist_ok=True)

    for name in names:
        type_name = ir['models'][name]['type_name']
        # The factory's fullest write sets every optional field NetBox takes
        # together, so the clearing tests can remove them all again. Its
        # probes are deleted before anything is recorded.
        try:
            include, left_out = factory.fullest_fields(name)
        except Unbuildable as exc:
            include, left_out = [], {}
        steps, reason = record(factory, name)
        entry = {'model': name, 'netbox_version': version}
        fullest = out / 'fullest' / f'{type_name}.tf'
        fullest.unlink(missing_ok=True)
        if steps is None:
            entry.update(status='no_fixture', reason=reason)
            (out / 'configs' / f'{type_name}.tf').unlink(missing_ok=True)
        else:
            renderer.off_version = []
            hcl_text, unresolved, unknown = renderer.render(steps)
            (out / 'configs' / f'{type_name}.tf').write_text(hcl_text)
            entry.update(status='fixture', objects=len(steps))
            if unresolved:
                entry['unresolved_references'] = unresolved
            if unknown:
                entry['fields_unknown_to_the_ir'] = unknown
            if renderer.off_version:
                entry['fields_not_on_this_version'] = renderer.off_version
            if include:
                full_steps, full_reason = record(factory, name, include)
                if full_steps is None:
                    entry['fullest'] = {'status': 'no_fixture', 'reason': full_reason}
                else:
                    full_text, _, _ = renderer.render(full_steps)
                    fullest.write_text(full_text)
                    entry['fullest'] = {'status': 'fixture', 'optional_fields': len(include)}
            if left_out:
                entry.setdefault('fullest', {})['left_out'] = dict(left_out)
        report[type_name] = entry
        mark = 'ok ' if entry['status'] == 'fixture' else '-- '
        print(f"{mark}{type_name}: {entry.get('objects', '')} {entry.get('reason', '')}".rstrip())

    report_path.write_text(json.dumps(dict(sorted(report.items())), indent=1) + '\n')
    for d in ('configs', 'fullest'):
        subprocess.run(['terraform', 'fmt', str(out / d)], check=True, stdout=subprocess.DEVNULL)
    built = sum(1 for e in report.values() if e['status'] == 'fixture')
    fullest = sum(1 for e in report.values() if (e.get('fullest') or {}).get('status') == 'fixture')
    print(f'\n{built} of {len(report)} resources have a fixture, {fullest} a fullest one; '
          f'report in {report_path.relative_to(ROOT)}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
