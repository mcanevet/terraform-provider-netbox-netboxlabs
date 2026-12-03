#!/usr/bin/env python3
"""
Write COVERAGE.md: per model, what the provider exposes, whether its
acceptance test passes, and every place the provider is approximate or relies
on something the data model does not record.

Nothing is left out of the provider; this is where its gaps are listed instead.

Usage:
    TF_ACC=1 go test ./internal/provider/ -run TestAcc -json > build/acc.json
    python3 tooling/coverage.py build/acc.json
"""

import argparse
import json
import os
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IR_PATH = ROOT / 'build' / 'ir.json'
TESTDATA = ROOT / 'internal' / 'provider' / 'testdata'


def fixtures_for(version):
    """The fixture report for the tested version's series, else the newest series'."""
    series = '.'.join(version.split('.')[:2])
    path = TESTDATA / series / 'fixtures.json'
    if not path.exists():
        reports = sorted(TESTDATA.glob('*/fixtures.json'), key=lambda p: tuple(int(x) for x in p.parent.name.split('.')))
        path = reports[-1] if reports else path
    return json.loads(path.read_text()) if path.exists() else {}
OUT = ROOT / 'COVERAGE.md'

ANSI = re.compile(r'\x1b\[[0-9;]*m')

# What each hand-written scenario in internal/provider/scenario_test.go covers.
SCENARIOS = {
    'TestAccTagsByName': 'Tags set by name; `default_tags` applied but kept out of a resource\'s `tags`',
    'TestAccListDataSources': 'Filters, repeated values, `limit`, no matches, and pagination',
    'TestAccPrimaryIPAttachments': 'Primary IPv4 and IPv6 on a device, primary IPv4 on a VM, primary MAC addresses on device and VM interfaces, an empty plan for the parents, import',
    'TestAccVirtualChassisMaster': 'A virtual chassis master set on one member, an empty plan for the chassis and members, moved in place to the other member, import, destroy',
    'TestAccAllocation': 'Every allocator, inherited VRF, group and RIR, update in place, replacement on a new allocation',
    'TestAccAllocationAdoption': 'An allocated address imported alongside `allocate_from` is kept, not replaced',
    'TestAccAllocationExhausted': 'Three parallel allocations from two free addresses: one fails, none duplicate',
    'TestAccAllocationConflicts': 'Setting both `address` and `allocate_from` is rejected at plan time',
    'TestAccGenericForeignKeyHalves': "An assigned object's type without its ID is rejected at plan time",
    'TestAccClearing': 'Every optional field the fixture factory can set, set on a new object and then left out of '
    'its configuration, which NetBox must clear; per resource under "Fields that did not clear"',
    'TestAccFileUploads': 'A device type image uploaded, uploaded again when the file changes, and cleared; '
    'an image attachment created with its image; import',
    'TestAccListFilterChecked': 'A misspelt list filter is rejected at plan time',
    'TestAccServicePorts': 'A service without `port_mappings` or the deprecated `ports` and `protocol` rejected at '
    'plan time; one written with `ports` and `protocol`, whose `port_mappings` NetBox fills again when its ports change',
    'TestAccSearch': 'Terraform Search: objects found by a filter lookup, with their identity, display name and, '
    'with `include_resource`, their state',
    'TestAccSearchUnknownFilter': 'Search rejects a filter NetBox would ignore, with a suggestion',
    'TestAccSecrets': 'A write-only password sent on create and again only when its version changes, checked by '
    'logging in; a readable secret stored, then moved to its write-only form and out of state, and back',
    'TestAccTokenPlaintext': 'A new token\'s plaintext kept from the create response through refreshes, checked by '
    'authenticating with it; its use leaves the plan empty',
    'TestAccTokenVersionKept': 'An imported v1 token keeps its version with `version` unset; setting `version = 2` '
    'replaces it with a v2 token',
}

# Resources the fixture recorder cannot build, and the scenario that tests them instead.
COVERED_BY_SCENARIO = {
    'image_attachment': 'TestAccFileUploads',
}


def scenario_count(scenarios):
    """How many scenarios passed, keeping apart those skipped for the Terraform version."""
    passed = sum(1 for r in scenarios.values() if r['result'] == 'pass')
    skipped = sum(1 for r in scenarios.values() if r['result'] == 'skip')
    out = f'{passed} of {len(SCENARIOS)} scenarios pass'
    return out + (f', {skipped} skipped on this Terraform or NetBox version' if skipped else '')


def test_results(path):
    """
    Per subtest of TestAccResources, and per other TestAcc* scenario:
    pass/fail/skip, and the first error or the reason for skipping.
    """
    results, scenarios, clearing = {}, {}, {}
    output = defaultdict(list)
    for line in Path(path).read_text().splitlines():
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue
        name = event.get('Test') or ''
        if not event.get('Package', '').endswith('/internal/provider'):
            continue
        if name.startswith('TestAccResources/'):
            key, into = name.split('/', 1)[1], results
        elif name.startswith('TestAccClearing/'):
            key, into = name.split('/', 1)[1], clearing
        elif name.startswith('TestAcc') and '/' not in name and name != 'TestAccResources':
            key, into = name, scenarios
        else:
            continue
        if event.get('Action') == 'output':
            output[name].append(ANSI.sub('', event.get('Output', '')))
        elif event.get('Action') in ('pass', 'fail', 'skip'):
            into[key] = {'result': event['Action'], 'seconds': event.get('Elapsed'), 'test': name}
    for r in list(results.values()) + list(scenarios.values()) + list(clearing.values()):
        if r['result'] == 'fail':
            r['error'] = first_error(output[r['test']])
        elif r['result'] == 'skip':
            reasons = re.findall(r'_test\.go:\d+: (.+)', ''.join(output[r['test']]))
            r['reason'] = reasons[-1].strip() if reasons else ''
    return results, scenarios, clearing


def tested_version(path, fixtures):
    """The NetBox version the results came from: logged by the run, else the environment, else the recording."""
    if Path(path).exists():
        match = re.search(r'acceptance tests against NetBox (\d+\.\d+\.\d+)', Path(path).read_text())
        if match:
            return match.group(1)
    return os.environ.get('NETBOX_VERSION') or next(iter(fixtures.values()), {}).get('netbox_version', 'n/a')


def first_error(lines):
    text = ''.join(lines)
    match = re.search(r'Error: (.+?)(?:\n\s*\n|\Z)', text, re.S)
    if not match:
        return ' '.join(text.split())[-300:]
    message = ' '.join(match.group(1).split())
    return message[:400]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[1])
    parser.add_argument('results', nargs='?', default=str(ROOT / 'build' / 'acc.json'))
    args = parser.parse_args(argv)

    if not IR_PATH.is_file():
        raise SystemExit('build/ir.json does not exist. Run make ir, which needs NETBOX_DATA_MODELS.')
    ir = json.loads(IR_PATH.read_text())
    fixtures = fixtures_for(tested_version(args.results, {}))
    results, scenarios, clearing = test_results(args.results) if Path(args.results).exists() else ({}, {}, {})
    models = ir['models']
    resources = {m['type_name']: m for m in models.values() if m['resource']}
    attachments = ir.get('attachments') or []
    lists = sum(1 for m in models.values() if m.get('list_name'))

    passed = sorted(t for t, r in results.items() if r['result'] == 'pass')
    failed = sorted(t for t, r in results.items() if r['result'] == 'fail')
    skipped = sorted(t for t, r in results.items() if r['result'] == 'skip')
    no_fixture = sorted(t for t in resources if fixtures.get(t, {}).get('status') != 'fixture')
    untested = sorted(t for t in resources if t not in results and t not in no_fixture)

    approx = []
    uploads = []
    for m in sorted(models.values(), key=lambda m: m['type_name']):
        for f in m['fields'].values():
            if f.get('api_only') and f['kind'] == 'json':
                approx.append((m['type_name'], f['attr'], f['api_only']['kind'], f['api_only'].get('writes')))
            if f['kind'] == 'file' and m['resource']:
                uploads.append((m['type_name'], f['attr']))
    endpoint_models = [m for m in models.values() if m['data_source']]
    supplied = sum(1 for m in endpoint_models for f in m['fields'].values() if f.get('supplied'))
    overwritten = sum(
        1 for m in endpoint_models for f in m['fields'].values() if any(s['overwrites'] for s in f.get('supplied') or [])
    )
    rewritten = sum(
        1 for m in endpoint_models for f in m['fields'].values() if set(f.get('normalisation') or []) - {'strip'}
    )
    stripped = sum(1 for m in endpoint_models for f in m['fields'].values() if f.get('normalisation'))
    replaced = sum(1 for m in endpoint_models for f in m['fields'].values() if f.get('read_only_on_update'))
    creators = sorted(m['type_name'] for m in endpoint_models if 'Creating one also creates' in m['description'])
    filters = sum(len(m.get('filters') or {}) for m in endpoint_models)
    filtered = sum(1 for m in endpoint_models if m.get('filters'))
    extensible = sum(1 for m in endpoint_models if m.get('filters_extensible_by'))

    fields = sum(len(m['fields']) for m in models.values() if m['data_source'])
    lines = [
        '# Coverage',
        '',
        f"Generated by `tooling/coverage.py` against NetBox {ir['netbox_versions'][0]} to "
        f"{ir['netbox_versions'][-1]}, {len(ir['netbox_versions'])} versions "
        f"(acceptance tests run on {tested_version(args.results, fixtures)}).",
        '',
        f'- **{len(resources)} resources**, **{len(attachments)} attachment resources**, '
        f'**{sum(1 for m in models.values() if m["data_source"])} data sources**, **{lists} list data sources** '
        f'and **{sum(1 for m in resources.values() if m.get("list_name"))} list resources** for Terraform Search, '
        f'exposing **{fields} fields**. Nothing the API exposes is omitted.',
        f'- **{len(passed)} of {len(resources)} resources pass** their acceptance test: apply, an empty plan '
        'after every step, import by ID matching what was applied, a read through the data source and the '
        'list data source, setting and then clearing `description` where the model has one, and destroy.',
        f'- **{len(failed)} fail**, '
        + (f'**{len(skipped)} {"is" if len(skipped) == 1 else "are"} skipped for a NetBox bug on this version**, '
           if skipped else '')
        + f'**{len(no_fixture)} {"has" if len(no_fixture) == 1 else "have"} no fixture**, '
        f'and {len(untested)} were not run.',
        f'- **{scenario_count(scenarios)}**, covering what no single fixture reaches.',
    ] + ([
        f'- **{sum(1 for r in clearing.values() if r["result"] == "pass")} of {len(clearing)} resources clear** every '
        'optional field the fixture factory could set on them together, once the configuration leaves it out.',
    ] if clearing else []) + [
        '',
    ]

    if failed:
        lines += ['## Failing acceptance tests', '', '| Resource | First error |', '| --- | --- |']
        for t in failed:
            err = results[t].get('error', '').replace('|', '\\|')
            lines.append(f'| `netbox_{t}` | {err} |')
        lines.append('')

    if skipped:
        lines += ['## Skipped for a NetBox bug', '', '| Resource | Why |', '| --- | --- |']
        for t in skipped:
            reason = results[t].get('reason', '').replace('|', '\\|')
            lines.append(f'| `netbox_{t}` | {reason} |')
        lines.append('')

    unclear = sorted(t for t, r in clearing.items() if r['result'] == 'fail')
    if unclear:
        lines += ['## Fields that did not clear', '', '| Resource | First error |', '| --- | --- |']
        for t in unclear:
            err = clearing[t].get('error', '').replace('|', '\\|')
            lines.append(f'| `netbox_{t}` | {err} |')
        lines.append('')
    unchecked = sorted(t for t, r in clearing.items() if r['result'] == 'skip')
    if unchecked:
        lines += ['## Clearing not checked', '', '| Resource | Why |', '| --- | --- |']
        for t in unchecked:
            reason = clearing[t].get('reason', '').replace('|', '\\|')
            lines.append(f'| `netbox_{t}` | {reason} |')
        lines.append('')

    lines += ['## Scenarios', '', '| Test | Covers | Result |', '| --- | --- | --- |']
    for name in sorted(set(SCENARIOS) | set(scenarios)):
        r = scenarios.get(name)
        outcome = r['result'] if r else 'not run'
        if r and (r.get('error') or r.get('reason')):
            outcome += ': ' + (r.get('error') or r.get('reason')).replace('|', '\\|')
        lines.append(f'| `{name}` | {SCENARIOS.get(name, "")} | {outcome} |')
    lines.append('')

    lines += [
        '## Not built yet',
        '',
        '- **Allocation recovery.** An apply interrupted after NetBox allocates, but before Terraform records the '
        'object, leaves the object in NetBox unmanaged. The claim markers that would let the next apply adopt it are '
        'designed in [design/allocation.md](design/allocation.md) but not built.',
        '- **Allocating several objects in one call.** NetBox can allocate a list atomically; `count` with '
        '`allocate_from` allocates one at a time.',
        '- **Retagging for `default_tags`.** Default tags are added when an object is created or its `tags` change; '
        'changing `default_tags` does not retag objects that already exist.',
        '- **Migrating community provider resources with no equivalent.** `netbox-migrate` comments out '
        '`netbox_device_tag` and says what to write instead; it does not fold the tag into the device itself.',
        '',
    ]

    if no_fixture:
        lines += [
            '## Resources without a fixture',
            '',
            'The fixture recorder could not build these, so they have no recorded fixture.',
            '',
            '| Resource | Why | Tested instead by |',
            '| --- | --- | --- |',
        ]
        for t in no_fixture:
            reason = fixtures.get(t, {}).get('reason', 'not recorded').replace('|', '\\|')
            scenario = COVERED_BY_SCENARIO.get(t)
            lines.append(f'| `netbox_{t}` | {reason} | {f"`{scenario}`" if scenario else "nothing yet"} |')
        lines.append('')

    if uploads:
        lines += [
            '## File uploads',
            '',
            'NetBox takes files only as multipart uploads, and reads them back as URLs. Each of these is set to '
            'the path of a local file, which the provider uploads: '
            + ', '.join(f'`netbox_{t}.{a}`' for t, a in uploads)
            + '. Each one NetBox reads back also has `_url`, where NetBox serves its copy, and `_sha256`, the hash '
            'of the local file read at plan time, so that changing the file plans a new upload. A device type is '
            'created first and its images uploaded after, because NetBox fails creating one with an image.',
            '',
        ]

    if approx:
        lines += [
            '## Approximate mappings',
            '',
            'These API-only fields have no type in the data model, so they are JSON attributes in the shape '
            'the NetBox API accepts.',
            '',
            '| Attribute | Kind | Writes |',
            '| --- | --- | --- |',
        ]
        for t, attr, kind, writes in approx:
            lines.append(f'| `netbox_{t}.{attr}` | {kind} | {writes or ""} |')
        lines.append('')

    lines += [
        '## NetBox behaviour the provider accounts for',
        '',
        'All of it read from the data model rather than written into the provider:',
        '',
        f'- **{supplied} fields NetBox fills in itself**, which are optional and computed. For the '
        f'{overwritten} where NetBox replaces a configured value, the provider says so after the write '
        "instead of Terraform's generic inconsistent-result error.",
        f'- **{stripped} fields NetBox normalises on write**, {rewritten} of them beyond trimming whitespace. '
        "A value is compared after applying NetBox's own steps, so normalisation is never drift.",
        f'- **{replaced} fields NetBox will not change after create**, where a change replaces the object.',
        f'- **{filters} list filters across {filtered} endpoints**, {extensible} of which also take custom fields. '
        'NetBox ignores a filter it does not know and returns every object, so a list data source rejects one at '
        'plan time, and a single-object data source looks up only by fields NetBox filters on. Two NetBox '
        "behaviours to know: TunnelTermination's `q` is accepted but filters nothing, and some filters answer an "
        'impossible value with a server error rather than a validation error.',
    ]
    if creators:
        lines.append(
            '- **Components created alongside**: ' + ', '.join(f'`netbox_{t}`' for t in creators)
            + ' create components from their type\'s templates, documented on each page.'
        )
    lines.append('')

    anomalies = ir.get('data_model_anomalies', [])
    if anomalies:
        lines += [
            '## Behaviour the data model does not record',
            '',
            'Resolved in this provider until the data model records them.',
            '',
        ]
        lines += [f'- {a}' for a in anomalies]
        lines.append('')

    renamed = [
        (m['type_name'], f['api'], f['attr'])
        for m in models.values()
        for f in m['fields'].values()
        if f['attr'] != f['api'] and m['data_source']
    ]
    if renamed:
        lines += ['## Attributes renamed for Terraform', '']
        lines += [
            f'- `netbox_{t}.{b}` is NetBox\'s `{a}`; Terraform reserves `{a}` in resource blocks.'
            for t, a, b in sorted(renamed)
        ]
        lines.append('')

    partial = sorted((m['type_name'], m['missing_operations']) for m in models.values() if m.get('missing_operations'))
    if partial:
        lines += [
            "## Models NetBox's API cannot manage",
            '',
            'NetBox lets the API create these but not take them through the rest of the lifecycle, so the provider '
            'has no resource for them, and no data source where NetBox cannot read them back:',
            '',
        ]
        order = ['read', 'list', 'update', 'delete']
        for t, ops in partial:
            ops = [o for o in order if o in ops]
            missing = ops[0] if len(ops) == 1 else ', '.join(ops[:-1]) + ' or ' + ops[-1]
            lines.append(f"- `{t}`: NetBox's API cannot {missing} it.")
        lines.append('')

    no_endpoint = sorted(name for name, m in models.items() if not m['endpoint'])
    lines += [
        '## Models without an API endpoint',
        '',
        'NetBox exposes no REST endpoint for these, so there is nothing to manage or read: '
        + ', '.join(f'`{n}`' for n in no_endpoint)
        + '.',
        '',
        '## Passing',
        '',
        ', '.join(f'`netbox_{t}`' for t in passed) or 'None yet.',
        '',
    ]

    OUT.write_text('\n'.join(lines))
    print(f'{len(passed)} passing, {len(failed)} failing, {len(no_fixture)} without a fixture, {len(untested)} not run; '
          f'{scenario_count(scenarios)}')
    print(f'wrote {OUT.relative_to(ROOT)}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
