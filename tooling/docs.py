#!/usr/bin/env python3
"""
Generate the registry documentation in docs/.

1. Write examples/: each resource's example is its acceptance-test fixture, so
   every example is exercised whenever the tests run; data source examples look
   the object up by its natural key where it has one, and list resource
   examples search by it.
2. Run tfplugindocs, which reads the provider's schema descriptions (built from
   the IR) and renders one page per resource, data source and list resource,
   and copies the guides in templates/guides.
3. Set each page's registry subcategory from its NetBox app, because 550
   ungrouped pages are not navigable.
4. Copy the README's preview notice onto the provider's front page, so the
   Registry and GitHub say the same.

Usage:
    python3 tooling/docs.py
"""

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IR_PATH = ROOT / 'build' / 'ir.json'
# Examples come from the newest series' fixtures.
CONFIGS = max(
    (d for d in (ROOT / 'internal' / 'provider' / 'testdata').iterdir() if (d / 'configs').is_dir()),
    key=lambda d: tuple(int(p) for p in d.name.split('.')),
) / 'configs'
EXAMPLES = ROOT / 'examples'
DOCS = ROOT / 'docs'

SUBCATEGORIES = {
    'circuits': 'Circuits',
    'core': 'Core',
    'dcim': 'DCIM',
    'extras': 'Customization and extras',
    'ipam': 'IPAM',
    'tenancy': 'Tenancy',
    'users': 'Users and permissions',
    'virtualization': 'Virtualization',
    'vpn': 'VPN',
    'wireless': 'Wireless',
}

PROVIDER_EXAMPLE = '''terraform {
  required_providers {
    netbox = {
      source  = "netboxlabs/netbox"
      version = ">= 0.1.0"
    }
  }
}

# server_url and api_token can also come from NETBOX_SERVER_URL and
# NETBOX_API_TOKEN.
provider "netbox" {
  server_url = "https://netbox.example.com"
  api_token  = var.netbox_api_token
}

variable "netbox_api_token" {
  type      = string
  sensitive = true
}
'''


def readable(config):
    """The fixture with its synthesised names made readable."""
    config = re.sub(r'zzconformance', 'example-', config)
    config = re.sub(r'Zzconformance', 'Example-', config)
    return config.replace('"subject"', '"example"')


def placeholder(field):
    if field['kind'] in ('int', 'ref'):
        return '1'
    if field['kind'] == 'bool':
        return 'true'
    if field['kind'] == 'enum' and field['enum'] and field['enum']['values']:
        return json.dumps(field['enum']['values'][0])
    return '"example"'


def write_examples(ir):
    if EXAMPLES.exists():
        shutil.rmtree(EXAMPLES)
    (EXAMPLES / 'provider').mkdir(parents=True)
    (EXAMPLES / 'provider' / 'provider.tf').write_text(PROVIDER_EXAMPLE)

    for model in ir['models'].values():
        name = f"netbox_{model['type_name']}"
        lookups = [
            f for f in model['fields'].values()
            if f['name_in_model'] in model['natural_key']
            and f['kind'] in ('string', 'int', 'enum', 'ref', 'bool')
        ] if model['natural_key'] else []
        if model['resource']:
            directory = EXAMPLES / 'resources' / name
            directory.mkdir(parents=True)
            config = CONFIGS / f"{model['type_name']}.tf"
            example = readable(config.read_text()) if config.exists() else ''
            if model.get('allocate_from'):
                example += allocation_example(ir, model)
            if example:
                (directory / 'resource.tf').write_text(example)
            (directory / 'import.sh').write_text(
                f'# Import by NetBox\'s numeric ID.\nterraform import {name}.example 123\n'
            )
        if model['data_source']:
            directory = EXAMPLES / 'data-sources' / name
            directory.mkdir(parents=True)
            if lookups:
                body = '\n'.join(f"  {f['attr']} = {placeholder(f)}" for f in sorted(lookups, key=lambda f: f['attr']))
            else:
                body = '  id = 1'
            (directory / 'data-source.tf').write_text(f'data "{name}" "example" {{\n{body}\n}}\n')
        if model.get('list_name'):
            directory = EXAMPLES / 'data-sources' / f"netbox_{model['list_name']}"
            directory.mkdir(parents=True)
            strings = [f['attr'] for f in sorted(lookups, key=lambda f: f['attr']) if f['kind'] == 'string']
            key = f'{strings[0]}__ic' if strings else 'q'
            (directory / 'data-source.tf').write_text(
                f'data "netbox_{model["list_name"]}" "example" {{\n  filters = {{\n    {key} = ["example"]\n  }}\n}}\n'
            )
            if model['resource']:
                # Terraform Search: `terraform query` reads list blocks from
                # .tfquery.hcl files.
                directory = EXAMPLES / 'list-resources' / name
                directory.mkdir(parents=True)
                (directory / 'list-resource.tfquery.hcl').write_text(
                    f'list "{name}" "example" {{\n  provider         = netbox\n  include_resource = true\n\n'
                    f'  config {{\n    filters = {{\n      {key} = ["example"]\n    }}\n  }}\n}}\n'
                )

    for attachment in ir['attachments']:
        directory = EXAMPLES / 'resources' / f"netbox_{attachment['type_name']}"
        directory.mkdir(parents=True)
        model = ir['models'][attachment['model']]
        field = model['fields'][attachment['field']]
        target = ir['models'][field['target']]['type_name']
        (directory / 'resource.tf').write_text(
            f'resource "netbox_{attachment["type_name"]}" "example" {{\n'
            f'  {attachment["parent_attr"]} = netbox_{model["type_name"]}.example.id\n'
            f'  {field["attr"]} = netbox_{target}.example.id\n'
            '}\n'
        )
        (directory / 'import.sh').write_text(
            f"# Import by the {attachment['parent_attr'].replace('_', ' ')}'s NetBox ID.\n"
            f"terraform import netbox_{attachment['type_name']}.example 123\n"
        )


def allocation_example(ir, model):
    """A second example: the same resource, with NetBox choosing the value."""
    allocator = model['allocate_from']
    source = allocator['sources'][0]
    inner = [f"{source['attr']} = netbox_{ir['models'][source['target']]['type_name']}.example.id"]
    inner += [f"{o['attr']} = 28" for o in allocator['options'] if o['required']]
    chosen = {allocator['allocates'], *allocator['inherits']}
    required = sorted(
        (f for f in model['fields'].values() if f['required'] and not f['read_only'] and f['attr'] not in chosen),
        key=lambda f: f['attr'],
    )
    body = ''.join(f'    {line}\n' for line in inner)
    rest = ''.join(f"  {f['attr']} = {placeholder(f)}\n" for f in required)
    return (
        f"\n# Or have NetBox choose {allocator['allocates']}:\n"
        f'resource "netbox_{model["type_name"]}" "allocated" {{\n'
        f'  allocate_from = {{\n{body}  }}\n{rest}}}\n'
    )


def set_subcategories(ir):
    by_name = {f"netbox_{m['type_name']}": m for m in ir['models'].values()}
    by_name |= {f"netbox_{m['list_name']}": m for m in ir['models'].values() if m.get('list_name')}
    by_name |= {f"netbox_{a['type_name']}": ir['models'][a['model']] for a in ir['attachments']}
    for kind in ('resources', 'data-sources', 'list-resources'):
        for page in (DOCS / kind).glob('*.md'):
            model = by_name.get(page.stem if page.stem.startswith('netbox_') else f'netbox_{page.stem}')
            if not model:
                continue
            subcategory = SUBCATEGORIES.get(model['app'] or '', 'Other')
            text = page.read_text()
            text = re.sub(r'^subcategory: ".*"$', f'subcategory: "{subcategory}"', text, count=1, flags=re.M)
            page.write_text(text)


README = ROOT / 'README.md'
PREVIEW = re.compile(r'<!-- preview -->\n(.*?)\n<!-- /preview -->', re.S)


def insert_preview():
    """
    Copy the README's preview notice onto the Registry's front page, before its
    example, so the two cannot drift apart. The README links to guides as
    Markdown files in docs/; the Registry links to them by name.
    """
    match = PREVIEW.search(README.read_text())
    if not match:
        raise SystemExit('README.md has no <!-- preview --> ... <!-- /preview --> notice')
    notice = re.sub(r'\]\(docs/(guides/[a-z0-9-]+)\.md\)', r'](\1)', match.group(1).strip())
    index = DOCS / 'index.md'
    index.write_text(index.read_text().replace('## Example Usage', notice + '\n\n## Example Usage', 1))


def main():
    if not IR_PATH.is_file():
        raise SystemExit('build/ir.json does not exist. Run make ir, which needs NETBOX_DATA_MODELS.')
    ir = json.loads(IR_PATH.read_text())
    for model in ir['models'].values():
        for name, field in model['fields'].items():
            field['name_in_model'] = name

    write_examples(ir)
    subprocess.run(['terraform', 'fmt', '-recursive', str(EXAMPLES)], check=True, stdout=subprocess.DEVNULL)
    subprocess.run(
        [
            'go', 'run', 'github.com/hashicorp/terraform-plugin-docs/cmd/tfplugindocs', 'generate',
            '--provider-dir', '..', '--provider-name', 'netbox', '--rendered-provider-name', 'NetBox',
        ],
        cwd=ROOT / 'tools',
        check=True,
    )
    set_subcategories(ir)
    insert_preview()
    pages = sum(1 for _ in DOCS.rglob('*.md'))
    print(f'{pages} pages in {DOCS.relative_to(ROOT)}/')
    return 0


if __name__ == '__main__':
    sys.exit(main())
