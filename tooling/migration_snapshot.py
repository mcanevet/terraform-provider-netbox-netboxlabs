#!/usr/bin/env python3
"""
Snapshot the community provider's schema for netbox-migrate's tests.

Reads `terraform providers schema -json` from a configuration that requires
e-breuninger/netbox at one version, and writes the attribute names, types and
whether each is configurable, which is all the tests in internal/migrate need.

Usage:
    terraform providers schema -json > schema.json
    python3 tooling/migration_snapshot.py schema.json 5.8.0
"""

import json
import sys
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / 'internal' / 'migrate' / 'testdata'


def kind(t):
    return t if isinstance(t, str) else t[0]


def block(b):
    out = {'attributes': {}, 'blocks': {}}
    for name, a in sorted(b.get('attributes', {}).items()):
        if name != 'id':
            # A nested attribute, as the plugin framework writes them, has a
            # nested_type in place of a type.
            t = kind(a['type']) if 'type' in a else 'nested'
            out['attributes'][name] = {'type': t, 'configurable': bool(a.get('optional') or a.get('required'))}
    for name, bt in sorted(b.get('block_types', {}).items()):
        out['blocks'][name] = block(bt['block'])
    return out


def main(argv):
    if len(argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    schemas = json.loads(Path(argv[0]).read_text())['provider_schemas']
    provider = schemas['registry.terraform.io/e-breuninger/netbox']
    snapshot = {
        'provider': 'e-breuninger/netbox',
        'version': argv[1],
        'provider_options': sorted(provider['provider']['block']['attributes']),
        'resources': {k: block(v['block']) for k, v in sorted(provider['resource_schemas'].items())},
        'data_sources': {k: block(v['block']) for k, v in sorted(provider['data_source_schemas'].items())},
    }
    out = OUT / f'e-breuninger-{argv[1]}.json'
    out.write_text(json.dumps(snapshot, indent=1, sort_keys=True))
    print(f'wrote {out}')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
