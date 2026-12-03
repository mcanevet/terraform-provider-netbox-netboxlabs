#!/usr/bin/env python3
"""
Compile NetBox's data models into the provider's model.

The provider does not contain per-resource code. A few generic implementations
are configured per model. This writes the full compiled model to --out, for
the docs, fixtures and coverage tooling. That file is not committed.
tooling/gen_models.py then writes the values the provider reads as Go literals
in internal/ir/models_gen.go, which is committed. A release diffs that file
(design/version-compatibility.md).

The model is the union of every NetBox version in the provider's supported
range, with per-version facts wherever they differ, so the runtime can gate a
plan against the version it is actually talking to (ADR-3).

Every field the API exposes is in the compiled model. A type outside the known
vocabulary stops compilation and is listed, rather than being dropped and
leaving the provider narrower than NetBox.

The data models are read from --root, or from the directory in
NETBOX_DATA_MODELS.

Usage:
    python3 tooling/compile_ir.py --series 4.6,4.7 --out build/ir.json
"""

import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from compat import (  # noqa: E402
    DEFAULT_MODELS_ROOT,
    INTERNAL_FIELD_PREFIX,
    SERVER_OWNED_FIELDS,
    clear_semantics,
    discover_versions,
    load_model,
    parse_version,
)

IR_VERSION = 1

DOCS_BASE = 'https://netboxlabs.com/docs/netbox/models'

OVERRIDES = Path(__file__).resolve().parent.parent / 'schema' / 'overrides.yaml'
OPERATIONS = Path(__file__).resolve().parent.parent / 'schema' / 'operations.yaml'

# The endpoint operations a resource's lifecycle needs.
LIFECYCLE = ('create', 'read', 'update', 'delete')

# Terraform reserves these as meta-arguments in resource and data source blocks.
RESERVED_ATTRIBUTES = frozenset(
    {'connection', 'count', 'depends_on', 'for_each', 'lifecycle', 'provider', 'provisioner'}
)


def reference_attr(api, kind):
    """
    A reference's attribute ends in _id, or _ids for a set, as references to
    other objects do across Terraform providers and in NetBox's own ID
    filters: a site's `region` is `region_id`, an interface's `tagged_vlans`
    `tagged_vlan_ids`.
    """
    if kind == 'ref':
        return f'{api}_id'
    if api.endswith('sses'):
        one = api[:-2]
    elif api.endswith('ies'):
        one = api[:-3] + 'y'
    elif api.endswith('s'):
        one = api[:-1]
    else:
        one = api
    return f'{one}_ids'


def attr_name(field):
    """A field's Terraform attribute name."""
    if field['kind'] in ('ref', 'ref_set'):
        return reference_attr(field['api'], field['kind'])
    if field['api'] in RESERVED_ATTRIBUTES:
        return f"netbox_{field['api']}"
    return field['api']

# A field whose API name has one of these words as a part, split on
# underscores, must be listed under secrets or not_secrets in
# schema/operations.yaml before the IR compiles.
SECRET_WORDS = frozenset(
    {'credential', 'credentials', 'key', 'passphrase', 'passwd', 'password', 'psk', 'secret', 'token'}
)

# The vocabulary the runtime knows how to map. Anything else stops compilation.
SCALAR_KINDS = {
    'string': ('string', None),
    'text': ('string', None),
    'uuid': ('string', 'uuid'),
    'date': ('string', 'date'),
    'datetime': ('string', 'datetime'),
    'duration': ('string', 'duration'),
    'wwn': ('string', 'wwn'),
    'macaddress': ('string', 'macaddress'),
    'ipaddress': ('string', 'ipaddress'),
    'ipnetwork': ('string', 'ipnetwork'),
    'content_type': ('string', 'content_type'),
    'int': ('int', None),
    'float': ('float', None),
    'bool': ('bool', None),
    'json': ('json', None),
    'list:content_type': ('string_set', 'content_type'),
    'list:string': ('string_list', None),
    'array:string': ('string_list', None),
    'array:ipnetwork': ('string_list', 'ipnetwork'),
    'array:int': ('int_list', None),
    'array:json': ('json_list', None),
    'list:json': ('json_list', None),
    'array:array:string': ('string_list_list', None),
    'array:intrange': ('int_list_list', 'intrange'),
}

# Help text that describes NetBox's web form rather than its API. Copying it
# into Terraform docs would be wrong, not just unhelpful.
UI_ONLY_HELP = {
    'A comma-separated list of tags.',
}

SHARED_DESCRIPTIONS = {
    'created': 'When NetBox created the object.',
    'last_updated': 'When the object was last modified.',
    'description': 'A brief description.',
    'comments': 'Free-form comments, in Markdown.',
    'name': 'Name of the object.',
    'slug': 'URL-friendly unique shorthand.',
    'tags': 'Names of the tags applied to the object. The tags must already exist.',
    'custom_fields': 'Custom field values, as a JSON object keyed by custom field name.',
    'owner': 'ID of the owner responsible for the object.',
}

# Singular forms the generic rule gets wrong.
SINGULAR_EXCEPTIONS = {'chassis': 'chassis'}


def humanise(name):
    return name.replace('_', ' ').strip()


def singularise(word):
    if word in SINGULAR_EXCEPTIONS:
        return SINGULAR_EXCEPTIONS[word]
    for plural, singular in (('ies', 'y'), ('sses', 'ss'), ('xes', 'x'), ('ches', 'ch')):
        if word.endswith(plural):
            return word[: -len(plural)] + singular
    if word.endswith('s') and not word.endswith('ss'):
        return word[:-1]
    return word


def class_snake(model_name):
    """NetBoxIPSecProfile -> ip_sec_profile. A fallback; endpoint names win."""
    base = model_name[len('NetBox') :] if model_name.startswith('NetBox') else model_name
    base = re.sub(r'(?<=[a-z])(?=[A-Z])', '_', base)
    base = re.sub(r'(?<=[A-Z])(?=[A-Z][a-z])', '_', base)
    return base.lower()


def endpoint_name(endpoint):
    """'ipam.ip_addresses' -> 'ip_address'. None for sub-path endpoints."""
    if not endpoint or '/' in endpoint:
        return None
    _, _, resource = endpoint.partition('.')
    words = resource.split('_')
    words[-1] = singularise(words[-1])
    return '_'.join(words)


def endpoint_path(endpoint):
    """'dcim.device_types' -> 'dcim/device-types', as NetBox routes it."""
    app, _, resource = endpoint.partition('.')
    return f'{app}/{resource.replace("_", "-")}'


def assign_type_names(models):
    """
    Resource type names come from NetBox's own endpoint names, which carry its
    spelling (ipsec_profile, l2vpn). Two apps can share an endpoint name —
    dcim and virtualization both have `interfaces` — and then no model keeps
    it: each says whose it is, by the reference in its natural key
    (device_interface, virtual_machine_interface), or failing that falls back
    to its class name.
    """

    candidates = {}
    for name, model in models.items():
        candidates[name] = endpoint_name(model.get('endpoint')) or class_snake(name)

    by_candidate = {}
    for name, candidate in candidates.items():
        by_candidate.setdefault(candidate, []).append(name)

    def owner(model):
        fields = model.get('fields') or {}
        return next((f for f in model.get('natural_key_fields') or []
                     if str((fields.get(f) or {}).get('type', '')).startswith('ref:')), None)

    assigned = {}
    for candidate, names in by_candidate.items():
        if len(names) == 1:
            assigned[names[0]] = candidate
            continue
        for n in names:
            parent = owner(models[n])
            assigned[n] = f'{parent}_{candidate}' if parent else class_snake(n)

    if len(set(assigned.values())) != len(assigned):
        clashes = sorted(v for v in set(assigned.values()) if list(assigned.values()).count(v) > 1)
        raise SystemExit(f'resource type names still collide after fallback: {clashes}')
    return assigned


def pluralise(word):
    if word.endswith(('s', 'x', 'ch', 'sh')):
        return word + 'es'
    if word.endswith('y') and word[-2:-1] not in 'aeiou':
        return word[:-1] + 'ies'
    return word + 's'


def assign_list_names(models, type_names):
    """
    List data sources take NetBox's plural endpoint names (ip_addresses). Where
    two endpoints share one, the model that keeps the singular name keeps the
    plural and the others pluralise their type name (device_interfaces); a plural
    that is already a singular name (virtual_chassis) gets a `_list` suffix.
    """

    candidates = {}
    for name, model in models.items():
        endpoint = model.get('endpoint')
        if endpoint and '/' not in endpoint:
            candidates[name] = endpoint.partition('.')[2]

    by_candidate = {}
    for name, candidate in candidates.items():
        by_candidate.setdefault(candidate, []).append(name)

    singular = set(type_names.values())
    assigned = {}
    for candidate, names in by_candidate.items():
        for n in names:
            keeps = len(names) == 1 or endpoint_name(models[n]['endpoint']) == type_names[n]
            plural = candidate if keeps else pluralise(type_names[n])
            assigned[n] = plural + '_list' if plural in singular else plural

    taken = list(assigned.values()) + list(singular)
    clashes = sorted({v for v in assigned.values() if taken.count(v) > 1})
    if clashes:
        raise SystemExit(f'list data source names collide: {clashes}')
    return assigned


def field_kind(field_type, enums, unknown):
    """Map a data-model type to a runtime kind, recording anything unknown."""

    if field_type.startswith('enum:'):
        enum = enums.get(field_type[len('enum:') :]) or {}
        return 'enum', None, {
            'base': 'int' if enum.get('base_type') == 'int' else 'string',
            'values': list((enum.get('values') or {}).values()),
            'exhaustive': bool(enum.get('exhaustive', False)),
        }
    if field_type == 'list:ref:NetBoxTag':
        # Tags are referenced by name, as practitioners write them and as the
        # community provider does; NetBox resolves {"name": ...} on write.
        return 'tag_names', 'NetBoxTag', None
    if field_type.startswith('list:ref:'):
        return 'ref_set', field_type[len('list:ref:') :], None
    if field_type.startswith('ref:'):
        targets = field_type[len('ref:') :]
        if '|' in targets:
            return 'polymorphic', targets.split('|'), None
        return 'ref', targets, None
    if field_type == 'list:object':
        # Members' types are in the field's `items`; see object_items.
        return 'object_list', None, None
    if field_type == 'file':
        return 'file', None, None
    if field_type.startswith('api_only:'):
        # An API-only field from a baseline older than format 1.10.0, which
        # recorded no type: JSON in the shape the API accepts.
        return 'json', None, None
    if field_type in SCALAR_KINDS:
        return SCALAR_KINDS[field_type][0], None, None
    unknown.add(field_type)
    return None, None, None


def field_format(field_type):
    if field_type in SCALAR_KINDS:
        return SCALAR_KINDS[field_type][1]
    return None


def object_items(items, enums, unknown):
    """The member attributes of a list:object field, each typed like a field."""
    out = {}
    for name, item_type in (items or {}).items():
        kind, target, enum = field_kind(item_type, enums, unknown)
        if kind not in ('string', 'int', 'float', 'bool', 'enum', 'ref'):
            unknown.add(f'list:object member {item_type}')
        out[name] = {'kind': kind, 'target': target, 'enum': enum, 'format': field_format(item_type)}
    return out


# The data model's closed vocabulary of write normalisation steps. Its README
# says a reader meeting a step it does not know should refuse the field rather
# than guess, which here means stopping compilation.
NORMALISATION_STEPS = frozenset({'strip', 'lowercase', 'uppercase', 'uppercase_hex_colon', 'empty_to_null'})


def regex_pattern(v):
    # Python's re module and Go's RE2 spell end-of-text differently, and flag 2
    # is re.IGNORECASE.
    pattern = v.get('pattern').replace('\\Z', '\\z')
    if (v.get('regex_flags') or 0) & 2:
        pattern = '(?i)' + pattern
    return pattern


def validators_of(field):
    out = {}
    for v in field.get('validators') or []:
        kind = v.get('type')
        if kind in ('min_value', 'max_value', 'min_length'):
            out[kind] = v.get('value')
        elif kind == 'regex':
            out.setdefault('patterns', []).append(regex_pattern(v))
        elif kind == 'forbidden_regex':
            out.setdefault('forbidden_patterns', []).append(regex_pattern(v))
        elif kind == 'format' and v.get('format') == 'slug':
            out.setdefault('patterns', []).append(r'^[-a-zA-Z0-9_]+$')
        elif kind == 'exclusion':
            out['exclude'] = v.get('values')
        else:
            # Server-side Python validators cannot be reproduced at plan time;
            # NetBox still enforces them at apply.
            out.setdefault('server_only', []).append(v.get('name') or v.get('format') or kind)
    if field.get('max_length') is not None:
        out['max_length'] = field['max_length']
    return out


def supplied_entry(entry):
    """One way NetBox fills a field, from the data model's supplied_by_netbox."""
    out = {
        'mechanism': entry.get('mechanism'),
        'from': entry.get('from'),
        'written_by': entry.get('written_by') or [],
        'overwrites': bool(entry.get('overwrites_sent_value', False)),
    }
    if entry.get('when_sent'):
        # Format 1.13.0: the fill happens only when these API fields are sent,
        # and then on every write that sends them.
        out['when_sent'] = list(entry['when_sent'])
    return out


def unique_alone(model):
    """The fields a version's model keeps unique on their own: a constraint of one field, with no condition."""
    return {
        c['fields'][0] for c in model.get('unique_constraints') or []
        if isinstance(c, dict) and len(c.get('fields') or []) == 1 and not c.get('condition')
    }


def version_field(model, field_name, field, enums, unknown, ratified, model_name):
    """One version's view of one field, or None when the API does not expose it."""

    if field.get('db_only') or field_name.startswith(INTERNAL_FIELD_PREFIX):
        return None

    # api_type, where present, is how the API carries a column whose storage
    # type says otherwise: an image column stores a path but takes an upload
    # (format 1.11.0).
    field_type = field.get('api_type') or field.get('type', '')
    kind, target, enum = field_kind(field_type, enums, unknown)
    api = field.get('api_name') or field_name

    polymorphic = None
    mapping = (field.get('api_mapping') or {}).get('polymorphic') or {}
    if kind == 'polymorphic':
        polymorphic = {'type_field': mapping.get('type_field'), 'id_field': mapping.get('id_field')}
    pair = {'type_field': mapping['type_field'], 'id_field': mapping['id_field']} \
        if mapping.get('type_field') and mapping.get('id_field') else None

    normalisation = list(field.get('normalisation') or [])
    for step in normalisation:
        if step not in NORMALISATION_STEPS:
            unknown.add(f'normalisation step {step}')

    supplied = [supplied_entry(entry) for entry in field.get('supplied_by_netbox') or []]

    return {
        'api': api,
        'type': field_type,
        'kind': kind,
        'format': field_format(field_type),
        'target': target,
        'enum': enum,
        'required': bool(field.get('required', True)),
        'read_only': bool(field.get('read_only', False)) or field_name in SERVER_OWNED_FIELDS,
        'write_only': bool(field.get('write_only', False)),
        'clear': clear_semantics(field),
        'has_default': 'default' in field,
        'default': field.get('default'),
        'default_from_config': bool(field.get('default_from_config', False)),
        'cleared_without': field.get('cleared_without') or [],
        'normalisation': normalisation,
        'supplied': supplied,
        'server_filled': bool(supplied),
        'read_only_on_update': bool(field.get('read_only_on_update', False)),
        'refused_on_update': field.get('on_update') == 'refused',
        # Format 1.19.0: the unit NetBox states for a number, or the field that
        # chooses it, and the field a slug's web form fills it from.
        'unit': field.get('unit'),
        'unit_field': field.get('unit_field'),
        'slug_source': field.get('slug_source'),
        'polymorphic': polymorphic,
        'pair': pair,
        'items': None,
        'validators': validators_of(field),
        'help': str(field.get('description') or '').strip(),
        'api_only': None,
        # Format 1.13.0: a field NetBox's own code treats as a secret, or the
        # keys of a JSON field that are secrets, per data source backend.
        'sensitive': bool(field.get('sensitive', False)),
        'sensitive_keys': field.get('sensitive_keys') or None,
    }


def api_only_field(field_name, spec, enums, unknown):
    on_write = spec.get('on_write')
    if 'type' in spec:
        field_type = spec['type']
        kind, target, enum = field_kind(field_type, enums, unknown)
    else:
        field_type = f"api_only:{spec.get('kind', 'unresolved')}"
        kind, target, enum = 'json', None, None
    required = bool(spec.get('required', False))
    return {
        'api': field_name,
        'type': field_type,
        'kind': kind,
        'format': field_format(field_type),
        'target': target,
        'enum': enum,
        'required': required,
        # not_saved: nothing saves it, and sending it fails the write.
        'read_only': on_write == 'not_saved',
        # instruction: acts on the write and is never returned.
        'write_only': on_write == 'instruction',
        'clear': 'unsupported',
        'has_default': False,
        'default': None,
        'default_from_config': False,
        'cleared_without': [],
        'normalisation': [],
        'supplied': [],
        # A saved API-only field is mostly the far side of a relation, so the
        # other side can fill it in: Provider.accounts from the accounts naming
        # the provider, Service.ports from port_mappings.
        'server_filled': on_write in (None, 'saved') and not required,
        'read_only_on_update': False,
        # Format 1.20.0: taken on create, and refused on any update, as 4.6's
        # Token.token is.
        'refused_on_update': spec.get('on_update') == 'refused',
        'polymorphic': None,
        'items': object_items(spec.get('items'), enums, unknown) if kind == 'object_list' else None,
        'validators': {},
        'help': '',
        'api_only': {'kind': spec.get('kind', 'unresolved'), 'writes': spec.get('writes'), 'on_write': on_write},
        'sensitive': bool(spec.get('sensitive', False)),
        'sensitive_keys': None,
    }


def response_only_field(field_name, spec, enums, unknown):
    """
    A field NetBox's responses carry and no write takes (format 1.16.0): a
    count, a value a method computes, or a related object read back. Always
    read-only.
    """
    field_type = spec.get('type', '')
    kind, target, enum = field_kind(field_type, enums, unknown)
    return {
        'api': field_name,
        'type': field_type,
        'kind': kind,
        'format': field_format(field_type),
        'target': target,
        'enum': enum,
        'required': False,
        'read_only': True,
        'write_only': False,
        'clear': 'unsupported',
        'has_default': False,
        'default': None,
        'default_from_config': False,
        'cleared_without': [],
        'normalisation': [],
        'supplied': [],
        'server_filled': False,
        'read_only_on_update': False,
        'polymorphic': None,
        'items': None,
        'validators': {},
        'help': '',
        'api_only': None,
        'sensitive': bool(spec.get('sensitive', False)),
        'sensitive_keys': None,
        'response_only': True,
    }


def per_version(values_by_version, versions):
    """Collapse a {version: value} map to a constant, or keep it when it varies."""
    present = [v for v in versions if v in values_by_version]
    distinct = {json.dumps(values_by_version[v], sort_keys=True) for v in present}
    if len(distinct) == 1:
        return values_by_version[present[0]], None
    return values_by_version[present[-1]], {v: values_by_version[v] for v in present}


def supplied_notes(field, type_names, attr_of=None):
    """One sentence per way NetBox fills the field, from supplied_by_netbox."""
    attr_of = attr_of or {}

    def named(name):
        return f'`{attr_of.get(name, name)}`'

    def source_of(path):
        # device_type.airflow is the device type's airflow.
        root, _, rest = path.partition('.')
        return f"the {humanise(root)}'s `{rest}`" if rest else named(root)

    out = []
    for entry in field['supplied']:
        source = entry['from']
        if entry.get('when_sent'):
            sent = ' and '.join(named(name) for name in entry['when_sent'])
            out.append(f'NetBox fills this from {sent} when they are sent and it is not.')
            continue
        if entry['mechanism'] == 'derived':
            writers = ', '.join(
                f'`netbox_{type_names[m]}`' if m in type_names else m for m in entry['written_by']
            ) or 'related objects'
            out.append(f'NetBox recalculates this when {writers} objects change.')
        elif entry['mechanism'] == 'authentication':
            out.append('NetBox sets this when someone authenticates, replacing a configured value.')
        elif entry['mechanism'] == 'data_sync':
            file = named(source) if source else 'its data file'
            out.append(f'NetBox replaces this with the content of the data file {file} names, whenever the object syncs.')
            if field['required']:
                out.append(
                    f'NetBox requires a value even when {file} is set, and then replaces it, '
                    'so this provider cannot manage an object bound to a data file.'
                )
        elif source and entry['overwrites']:
            root = source.split('.')[0]
            out.append(f'NetBox copies this from {source_of(source)} whenever {named(root)} is set, replacing a configured value.')
        elif source:
            out.append(f'NetBox copies this from {source_of(source)} when it is left unset.')
        elif entry['overwrites']:
            out.append('NetBox sets this itself, replacing a configured value.')
        elif field['api'] == 'custom_fields':
            out.append('NetBox fills in the defaults of configured custom fields.')
        else:
            out.append('NetBox sets this when it is left unset.')
    return out


# Only steps worth a reader's attention: nearly every text field trims
# surrounding whitespace, which goes without saying.
NORMALISATION_PHRASES = {
    'lowercase': 'lower-cased',
    'uppercase': 'upper-cased',
    'uppercase_hex_colon': 'as upper-case octets separated by colons',
    'empty_to_null': 'with an empty value as null',
}


def normalisation_notes(steps):
    phrases = [NORMALISATION_PHRASES[s] for s in steps if s in NORMALISATION_PHRASES]
    if not phrases:
        return []
    return [f"NetBox stores this {', '.join(phrases)}."]


# The data model's units (format 1.19.0) as a description reads them; a unit not
# listed here is written as its symbol.
UNIT_WORDS = {
    'W': 'watts', 'kW': 'kilowatts', 'V': 'volts', 'A': 'amperes', 'U': 'rack units', 'mm': 'millimetres',
    's': 'seconds', 'min': 'minutes', 'B': 'bytes', 'KB': 'kilobytes', 'MB': 'megabytes',
}


def describe_field(attr, field, models_by_name, type_names, immutable=False, attr_of=None, newest=None):
    """
    Terse, correct attribute documentation built from facts the IR carries.
    immutable: the model lists the field in immutable_references.
    attr_of: the model's attribute names by field name, for naming others.
    newest: the newest NetBox version compiled.
    """
    attr_of = attr_of or {}

    # NetBox ignores a change after create, or refuses it.
    fixed = field['read_only_on_update'] or immutable
    help_text = field['help']
    trivial = (
        not help_text
        or help_text.lower() in (humanise(attr).lower(), humanise(field['api']).lower())
        or help_text in UI_ONLY_HELP
    )
    kind = field['kind']

    if field['api'] in SHARED_DESCRIPTIONS:
        text = SHARED_DESCRIPTIONS[field['api']]
    elif kind == 'polymorphic':
        halves = field['polymorphic'] or {}
        text = (
            'The object this is assigned to, as its content type and ID. '
            f"Set it through `{halves.get('type_field')}` and `{halves.get('id_field')}`."
        )
    elif not trivial:
        text = help_text[0].upper() + help_text[1:]
        if not text.endswith('.'):
            text += '.'
    elif kind == 'ref' and field['target'] in type_names:
        text = f"ID of the `netbox_{type_names[field['target']]}`."
    elif kind == 'ref_set' and field['target'] in type_names:
        text = f"IDs of `netbox_{type_names[field['target']]}` objects."
    elif kind == 'json' and field['api_only']:
        text = f'{humanise(attr).capitalize()}, as JSON in the shape the NetBox API accepts.'
    elif kind == 'object_list':
        writes = (field['api_only'] or {}).get('writes')
        made = f", each saved as a `netbox_{type_names[writes]}`" if writes in type_names else ''
        text = f'{humanise(attr).capitalize()}, as a list of objects{made}.'
    else:
        text = humanise(field['api']).capitalize() + '.'

    notes = []
    enum = field['enum']
    if enum and enum['exhaustive'] and len(enum['values']) <= 12:
        notes.append('One of ' + ', '.join(f'`{v}`' for v in enum['values']) + '.')
    elif enum and not enum['exhaustive']:
        notes.append('NetBox accepts its built-in values plus any added through `FIELD_CHOICES`.')
    if field['has_default'] and field['default'] not in (None, {}, [], '') and not field['read_only']:
        if fixed:
            notes.append(
                f"Defaults to `{json.dumps(field['default'])}` for a new object; "
                'left unset, an existing object keeps its value.'
            )
        else:
            notes.append(f"Defaults to `{json.dumps(field['default'])}`.")
    if field['default_from_config']:
        notes.append("Defaults to the value set in NetBox's configuration.")
    for sentence in supplied_notes(field, type_names, attr_of):
        if sentence not in notes:
            notes.append(sentence)
    if field['server_filled'] and not field['supplied']:
        notes.append('NetBox fills this in from related objects.')
    if field['cleared_without']:
        others = ', '.join(f'`{attr_of.get(c, c)}`' for c in field['cleared_without'])
        notes.append(f'NetBox clears this when {others} is unset.')
    notes += normalisation_notes(field['normalisation'])
    if field.get('unit') == '%':
        notes.append('A percentage.')
    elif field.get('unit'):
        notes.append(f"In {UNIT_WORDS.get(field['unit'], field['unit'])}.")
    elif field.get('unit_field'):
        notes.append(f"In the unit `{attr_of.get(field['unit_field'], field['unit_field'])}` sets.")
    if field.get('slug_source'):
        notes.append(f"NetBox's web form fills this in from `{attr_of.get(field['slug_source'], field['slug_source'])}`.")
    on_write = (field['api_only'] or {}).get('on_write')
    if on_write == 'instruction':
        notes.append('Sent when the object is created, and never read back.')
    elif field['write_only']:
        notes.append('Write-only: sent to NetBox but never stored in Terraform state.')
    if on_write == 'not_saved':
        notes.append('Read-only: NetBox fills it in, and refuses a write that sets it.')
    if fixed and not field['read_only']:
        notes.append('Changing this replaces the object.')
    if field['since'] != field['first_supported']:
        notes.append(f"Requires NetBox {field['since']} or later.")
    if field['until']:
        notes.append(f"Not available after NetBox {field['until']}.")
    if field.get('required_in'):
        required = field['required_in']
        span = f'{required[0]} to {required[-1]}' if len(required) > 1 else required[0]
        notes.append(f'Required on NetBox {span}.')
    if field.get('writable_in'):
        writable, last = field['writable_in'], field['until'] or newest
        if last is None or writable[-1] == last:
            notes.append(f'Writable from NetBox {writable[0]}.')
        elif writable[0] == field['since']:
            notes.append(f'Writable up to NetBox {writable[-1]}.')
        else:
            notes.append(f"Writable on NetBox {', '.join(writable)}.")

    return ' '.join([text] + notes)


def compile_ir(versions, root=DEFAULT_MODELS_ROOT):
    versions = sorted(versions, key=parse_version)
    schemas = {v: load_model(v, root) for v in versions}
    unknown = set()

    # Per model, per field, per version views.
    model_views = {}
    anomalies = set()
    for version, schema in schemas.items():
        enums = schema.get('enums') or {}
        ratified = schema.get('ratified') or {}
        for model_name, model in (schema.get('models') or {}).items():
            view = model_views.setdefault(model_name, {'versions': {}, 'fields': {}})
            view['versions'][version] = model
            exposed = {}
            for field_name, field in (model.get('fields') or {}).items():
                vf = version_field(model, field_name, field, enums, unknown, ratified, model_name)
                if vf is not None:
                    exposed[field_name] = vf
            for field_name, spec in (model.get('api_only_fields') or {}).items():
                if field_name not in (model.get('fields') or {}):
                    exposed[field_name] = api_only_field(field_name, spec, enums, unknown)
            for field_name, spec in (model.get('response_only_fields') or {}).items():
                if field_name not in exposed:
                    exposed[field_name] = response_only_field(field_name, spec, enums, unknown)

            # Two fields claiming one wire name means the data model has missed a
            # db_only mark: a column renamed for the API (api_name) takes the
            # name, and the column it shadows has no API representation.
            by_wire = {}
            for field_name, vf in exposed.items():
                by_wire.setdefault(vf['api'], []).append(field_name)
            for wire, claimants in by_wire.items():
                if len(claimants) < 2:
                    continue
                renamed = [n for n in claimants if n != wire]
                if len(renamed) != 1:
                    raise SystemExit(f'{model_name} {version}: {claimants} all claim wire name {wire!r}')
                for shadowed in (n for n in claimants if n == wire):
                    del exposed[shadowed]
                    anomalies.add(
                        f'{model_name}.{shadowed} is shadowed on the wire by {renamed[0]} '
                        f"(api_name {wire!r}) and should be marked db_only"
                    )

            for field_name, vf in exposed.items():
                view['fields'].setdefault(field_name, {})[version] = vf

    if unknown:
        lines = []
        for model_name, view in sorted(model_views.items()):
            for field_name, by_version in sorted(view['fields'].items()):
                for vf in by_version.values():
                    if vf['type'] in unknown:
                        lines.append(f'  {model_name}.{field_name}: {vf["type"]}')
                        break
        raise SystemExit(
            'unknown field types; teach the runtime these before compiling:\n'
            + '\n'.join(sorted(set(lines)))
        )

    # Observed behaviour the data model has not caught up with yet.
    overlay = {}
    if OVERRIDES.exists():
        import yaml

        overlay = yaml.safe_load(OVERRIDES.read_text()) or {}
    for path, override in (overlay.get('fields') or {}).items():
        model_name, _, field_name = path.partition('.')
        by_version = (model_views.get(model_name) or {}).get('fields', {}).get(field_name)
        if not by_version:
            raise SystemExit(f'schema/overrides.yaml: {path} is not a field the API exposes')
        # An override uses the data model's own keys, so it can be deleted the
        # moment the data model records the same fact.
        for vf in by_version.values():
            if 'normalisation' in override:
                vf['normalisation'] = list(override['normalisation'])
            if 'supplied_by_netbox' in override:
                vf['supplied'] = [supplied_entry(e) for e in override['supplied_by_netbox']]
                vf['server_filled'] = bool(vf['supplied'])
        anomalies.add(f'{path}: {" ".join(str(override.get("evidence", "")).split())} (override; until the data model records it)')
    for model_name, override in (overlay.get('models') or {}).items():
        view = model_views.get(model_name)
        if not view:
            raise SystemExit(f'schema/overrides.yaml: {model_name} is not a model in the data model')
        immutable = override.get('immutable_references') or []
        for field_name in immutable:
            if field_name not in view['fields']:
                raise SystemExit(f'schema/overrides.yaml: {model_name}.{field_name} is not a field the API exposes')
        for vm in view['versions'].values():
            vm['immutable_references'] = sorted(set(vm.get('immutable_references') or []) | set(immutable))
        anomalies.add(f'{model_name}: {" ".join(str(override.get("evidence", "")).split())} (override; until the data model records it)')

    latest_models = {name: view['versions'][max(view['versions'], key=parse_version)] for name, view in model_views.items()}
    type_names = assign_type_names(latest_models)
    list_names = assign_list_names(latest_models, type_names)

    ir_models = {}
    for model_name in sorted(model_views):
        view = model_views[model_name]
        present = [v for v in versions if v in view['versions']]
        latest = view['versions'][present[-1]]
        endpoint = latest.get('endpoint')
        # What each version's endpoint answers (format 1.12.0); None where the
        # data model does not say, which is taken as everything.
        operations = {v: view['versions'][v].get('endpoint_operations') for v in present}

        def answers(v, *ops):
            return operations[v] is None or set(ops) <= set(operations[v])

        # A resource needs the whole lifecycle: Terraform reads back what it
        # creates and deletes what it destroys.
        managed = {
            v: bool(view['versions'][v].get('api_managed', True))
            and bool(view['versions'][v].get('endpoint'))
            and answers(v, *LIFECYCLE)
            for v in present
        }
        managed_any = any(managed.values())
        managed_in = [v for v in present if managed[v]] if managed_any and not all(managed.values()) else None
        writable_endpoint = any(view['versions'][v].get('api_managed', True) and view['versions'][v].get('endpoint') for v in present)
        missing_operations = sorted(
            {op for v in present if operations[v] is not None for op in (*LIFECYCLE, 'list') if op not in operations[v]}
        ) if writable_endpoint and not managed_any else []
        content_type = latest.get('content_type') or ''
        app, _, short = content_type.partition('.')

        # A field NetBox refuses to change after create, by a check constraint
        # (immutable_references) or by a setter that raises (on_update: refused),
        # is fixed at creation.
        fixed_at_create = set(latest.get('immutable_references') or []) | {
            name for name, by_version in view['fields'].items()
            if any(vf.get('refused_on_update') for v, vf in by_version.items() if v in present)
        }

        # Descriptions name other fields by their attributes.
        attr_of = {}
        for field_name, by_version in view['fields'].items():
            in_range = [v for v in present if v in by_version]
            if in_range:
                attr_of[field_name] = attr_name(by_version[in_range[-1]])

        fields = {}
        for field_name in sorted(view['fields']):
            by_version = view['fields'][field_name]
            field_present = [v for v in present if v in by_version]
            newest = dict(by_version[field_present[-1]])

            newest['since'] = field_present[0]
            newest['until'] = None if field_present[-1] == versions[-1] else field_present[-1]
            newest['first_supported'] = versions[0]

            required = {v: by_version[v]['required'] for v in field_present}
            newest['required'], required_in = per_version(required, field_present)
            if required_in:
                newest['required_in'] = [v for v in field_present if required[v]]
                newest['required'] = False

            writable = {v: not by_version[v]['read_only'] for v in field_present}
            if any(writable.values()) and not all(writable.values()):
                newest['writable_in'] = [v for v in field_present if writable[v]]
                newest['read_only'] = False

            clear = {v: by_version[v]['clear'] for v in field_present}
            newest['clear'], clear_by_version = per_version(clear, field_present)
            if clear_by_version:
                newest['clear_by_version'] = clear_by_version

            if newest['enum']:
                union = []
                for v in field_present:
                    for value in by_version[v]['enum']['values']:
                        if value not in union:
                            union.append(value)
                spans = {}
                for value in union:
                    has = [v for v in field_present if value in by_version[v]['enum']['values']]
                    if has != field_present:
                        spans[str(value)] = has
                newest['enum'] = dict(newest['enum'], values=union)
                if spans:
                    newest['enum']['values_in'] = spans

            # A secret in any supported version is a secret in the union.
            keys = {}
            for v in field_present:
                for backend, names in (by_version[v].get('sensitive_keys') or {}).items():
                    keys.setdefault(backend, set()).update(names)
            sensitive = any(by_version[v].get('sensitive') for v in field_present)
            newest.pop('sensitive', None)
            newest.pop('sensitive_keys', None)
            if not newest.get('response_only'):
                newest.pop('response_only', None)
            if sensitive or keys:
                newest['secret'] = True
            if keys:
                newest['sensitive_keys'] = {b: sorted(n) for b, n in sorted(keys.items())}

            attr = attr_name(newest)
            newest['attr'] = attr

            newest['description'] = describe_field(
                attr, newest, latest_models, type_names,
                immutable=field_name in fixed_at_create,
                attr_of=attr_of,
                newest=versions[-1],
            )
            del newest['help']
            newest.pop('refused_on_update', None)
            del newest['first_supported']
            fields[field_name] = newest

        # A field the data model records under another name in a later
        # version, with the same wire name, is one attribute: 4.6 reads a
        # tree's _depth off its level column, 4.7 computes it.
        by_attr = {}
        for field_name, field in fields.items():
            by_attr.setdefault(field['attr'], []).append(field_name)
        for attr, names in by_attr.items():
            if len(names) != 2:
                continue
            older, newer = sorted(names, key=lambda n: parse_version(fields[n]['since']))
            a, b = fields[older], fields[newer]
            if a['until'] and parse_version(a['until']) < parse_version(b['since']) and a['kind'] == b['kind'] \
                    and a['api'] == b['api']:
                b['since'] = a['since']
                del fields[older]

        # NetBox refuses a generic foreign key's type without its ID, and the
        # ID without its type, so the two halves are set together.
        for field in list(fields.values()):
            pair = field.pop('pair', None)
            halves = [fields.get(pair['type_field']), fields.get(pair['id_field'])] if pair else []
            if halves and all(h is not None and not h['read_only'] for h in halves):
                for half, other in ((halves[0], halves[1]), (halves[1], halves[0])):
                    half['set_with'] = other['attr']
                    half['description'] += f" Set together with `{other['attr']}`."

        # A rule refusing a write that leaves one of the model's own fields
        # unset, such as a service without port_mappings: checked at plan time
        # on create. Other validation rules are NetBox's to enforce.
        refused = {}
        for v in present:
            for rule in view['versions'][v].get('validation_rules') or []:
                condition = rule.get('condition') or {}
                if rule.get('type') == 'refuses_when' and list(condition) == ['unset'] and len(condition['unset']) == 1:
                    refused.setdefault(condition['unset'][0], []).append(v)
        for field_name, refused_in in refused.items():
            field = fields.get(field_name)
            if not field or field['read_only']:
                continue
            field['refused_unset_in'] = refused_in
            sent = [attr_of.get(name, name) for s in field['supplied'] for name in s.get('when_sent') or []]
            unless = f", unless {' and '.join(f'`{n}`' for n in sent)} are sent to fill it" if sent else ''
            field['description'] += f' NetBox refuses to create one without it{unless}.'

        # The provider adds url, the object's API address, to every model.
        attrs = [f['attr'] for f in fields.values()] + ['url']
        # An upload's resource attribute is the local path, beside two computed
        # ones the provider adds: the URL NetBox serves it from and its hash.
        attrs += [f"{f['attr']}{suffix}" for f in fields.values()
                  if f['kind'] == 'file' and not f.get('write_only') for suffix in ('_url', '_sha256')]
        if endpoint and (len(set(attrs)) != len(attrs) or 'id' in attrs):
            clashes = sorted({a for a in attrs if attrs.count(a) > 1 or a == 'id'})
            raise SystemExit(f'{model_name}: attribute names collide: {clashes}')

        description = str(latest.get('description') or humanise(class_snake(model_name))).strip()
        description = description[0].upper() + description[1:]
        if not description.endswith('.'):
            description += '.'

        # Components NetBox creates alongside the object, from its type's
        # templates. A configuration that also declares them collides.
        creates = latest.get('on_create_creates') or []
        if creates:
            via = sorted({c.get('via') for c in creates if c.get('via')})
            # A created model without an endpoint has no resource to name.
            made = ', '.join(sorted(
                f"`netbox_{type_names[c['model']]}`"
                if (latest_models.get(c['model']) or {}).get('endpoint')
                else humanise(class_snake(c['model'])) + 's'
                for c in creates
                if c.get('model') in type_names
            ))
            description += (
                f" Creating one also creates its components from the templates on its "
                f"{' or '.join(f'`{v}`' for v in via)}: {made}. Declaring those components "
                "separately conflicts with the ones NetBox made."
            )
            # The condition most components share: Module skips them when
            # replicate_components is false, and adopts existing ones instead
            # when adopt_components is true.
            def conditions(key):
                seen = Counter(json.dumps(c.get(key), sort_keys=True) for c in creates if c.get(key))
                if not seen:
                    return ''
                common = json.loads(seen.most_common(1)[0][0])
                return ' and '.join(f'`{k}` to `{json.dumps(v)}`' for k, v in common.items())

            skip, adopt = conditions('skipped_if'), conditions('adopts_if')
            if skip:
                description += f' Set {skip} to skip them'
                description += f', or {adopt} to adopt matching existing components instead.' if adopt else '.'

        # What the list endpoint filters by (format 1.11.0): the union across
        # versions, with the versions a filter is in where that is not all of
        # them. None where the data model does not say, so nothing is checked.
        filters = None
        for v in present:
            stated = view['versions'][v].get('filters')
            if stated is None:
                continue
            filters = filters or {}
            for name, spec in stated.items():
                entry = filters.setdefault(name, {'lookups': [], 'versions': []})
                entry['lookups'] = sorted(set(entry['lookups']) | set((spec or {}).get('lookups') or []))
                entry['versions'].append(v)
        for entry in (filters or {}).values():
            if entry['versions'] == present:
                entry['versions'] = None
        extensible = sorted({view['versions'][v].get('filters_extensible_by') for v in present} - {None})

        # An endpoint that takes writes but a model with nothing to write,
        # such as 4.6.0's scripts, which come from script modules: a resource
        # could only create an empty object.
        if managed_any and not any(not f['read_only'] for f in fields.values()):
            managed_any, managed_in = False, None

        ir_models[model_name] = {
            'type_name': type_names[model_name],
            'description': description,
            'filters': filters,
            'filters_extensible_by': extensible[0] if extensible else None,
            'content_type': content_type or None,
            'app': app or None,
            'endpoint': endpoint_path(endpoint) if endpoint else None,
            'resource': managed_any,
            # A model NetBox lets the API create, but not manage end to end.
            'missing_operations': missing_operations,
            'managed_in': managed_in,
            'data_source': bool(endpoint) and any(answers(v, 'read') for v in present),
            'list_name': list_names.get(model_name) if any(answers(v, 'list') for v in present) else None,
            'private': bool(latest.get('private', False)),
            'since': present[0],
            'until': None if present[-1] == versions[-1] else present[-1],
            'natural_key': latest.get('natural_key_fields') or [],
            'unique_fields': sorted(set.intersection(*(unique_alone(view['versions'][v]) for v in present))),
            'immutable': sorted(fixed_at_create),
            'docs_url': f'{DOCS_BASE}/{app}/{short}/' if app and short else None,
            'fields': fields,
        }

    attachments, not_secrets = apply_operations(ir_models, type_names, set(list_names.values()))

    first = schemas[versions[0]]
    return {
        'ir_version': IR_VERSION,
        'netbox_versions': versions,
        'source': {
            'schema_version': first.get('schema_version'),
        },
        # Resolved here until the data model records them.
        'data_model_anomalies': sorted(anomalies),
        'models': ir_models,
        'attachments': attachments,
        'not_secrets': not_secrets,
    }


def apply_operations(ir_models, type_names, list_names):
    """
    Carry schema/operations.yaml into the IR: allocate_from on the models that
    have an allocation endpoint, and a resource per attachment. Every name is
    checked against the data model, so an overlay that drifts from NetBox stops
    the build instead of shipping a broken attribute.
    """

    import yaml

    ops = yaml.safe_load(OPERATIONS.read_text()) or {}
    wire = ops.get('allocation') or {}

    def field_of(model_name, field_name, where):
        model = ir_models.get(model_name)
        if not model or not model['resource']:
            raise SystemExit(f'schema/operations.yaml {where}: {model_name} is not a managed model')
        field = model['fields'].get(field_name)
        if not field:
            raise SystemExit(f'schema/operations.yaml {where}: {model_name} has no field {field_name}')
        return model, field

    for model_name, spec in (ops.get('allocators') or {}).items():
        where = f'allocators.{model_name}'
        model, allocated = field_of(model_name, spec['allocates'], where)
        inherits = [field_of(model_name, name, where)[1] for name in spec.get('inherits') or []]
        sources = []
        for source in spec['sources']:
            target = ir_models.get(source['target'])
            if not target or not target['endpoint'] or not source['path'].startswith(target['endpoint'] + '/{id}/'):
                raise SystemExit(f"schema/operations.yaml {where}: {source['path']} is not under {source['target']}'s endpoint")
            sources.append({
                'attr': source['attribute'],
                'target': source['target'],
                'path': source['path'],
                'description': f"ID of the `netbox_{target['type_name']}` to allocate from.",
            })
        options = [
            {
                'attr': o['attribute'],
                'kind': o['kind'],
                'required': bool(o.get('required', False)),
                'description': o['description'],
            }
            for o in spec.get('options') or []
        ]
        names = [s['attr'] for s in sources] + [o['attr'] for o in options]
        if len(set(names)) != len(names):
            raise SystemExit(f'schema/operations.yaml {where}: allocate_from attributes collide: {names}')

        one_of = ' or '.join(f'`{s["attr"]}`' for s in sources)
        model['allocate_from'] = {
            'allocates': allocated['attr'],
            'inherits': [f['attr'] for f in inherits],
            'sources': sources,
            'options': options,
            'exhausted_status': wire.get('exhausted_status'),
            'retry_on_status': wire.get('retry_on_status') or [],
            'description': (
                f"Have NetBox choose `{allocated['attr']}`: the first free one in the given {one_of}. "
                f"Set this or `{allocated['attr']}`. Changing the source allocates afresh, replacing the object."
            ),
        }
        allocated['description'] += ' Set this or `allocate_from`.'
        for f in inherits:
            f['description'] += ' When allocating, NetBox sets it from the source.'

    attachments = []
    for spec in ops.get('attachments') or []:
        where = f"attachments {spec['model']}.{spec['field']}"
        model, field = field_of(spec['model'], spec['field'], where)
        if field['kind'] != 'ref' or field['read_only']:
            raise SystemExit(f'schema/operations.yaml {where}: only a writable reference can be attached')
        parent = model['type_name']
        type_name = f"{parent}_{field['api']}"
        if type_name in type_names.values() or type_name in list_names:
            raise SystemExit(f'schema/operations.yaml {where}: {type_name} is already a type name')
        target = ir_models[field['target']]['type_name']
        noun = humanise(parent)
        requires = spec.get('requires', "assigned to one of the {noun}'s own interfaces")
        attachments.append({
            'type_name': type_name,
            'model': spec['model'],
            'field': spec['field'],
            'parent_attr': reference_attr(parent, 'ref'),
            'description': (
                f"Sets `{field['attr']}` on a `netbox_{parent}`. NetBox only accepts a `netbox_{target}` that is "
                f"{requires.format(noun=noun)}, so the `netbox_{target}` depends on the {noun} and the "
                f"{noun} cannot name it when it is created; this resource sets it once both exist. Destroying it "
                f"clears `{field['attr']}`."
            ),
        })
        field['attached_by'] = type_name
        this = requires.replace('the {noun}', 'this {noun}').format(noun=noun)
        field['description'] += f' Use `netbox_{type_name}` when the `netbox_{target}` is {this}.'

    not_secrets = apply_secrets(ir_models, ops.get('secrets') or {}, ops.get('not_secrets') or {})
    return sorted(attachments, key=lambda a: a['type_name']), not_secrets


def apply_secrets(ir_models, secrets, not_secrets):
    """
    Apply HashiCorp's convention to every secret: the fields the data model
    marks sensitive (format 1.13.0), and the ones schema/operations.yaml adds.
    A writable secret NetBox never returns is named <name>_wo, a readable one
    gains a write-only <name>_wo alternative, and either way <name>_wo_version
    beside it sends a new value (design/secrets.md). Stops when a field whose
    name suggests a secret is neither a secret nor reviewed as not one.
    """

    def lookup(path, where):
        model_name, _, field_name = path.partition('.')
        field = ((ir_models.get(model_name) or {}).get('fields') or {}).get(field_name)
        if not field:
            raise SystemExit(f'schema/operations.yaml {where}: {path} is not a field the API exposes')
        return ir_models[model_name], field

    for path in secrets:
        where = f'secrets.{path}'
        _, field = lookup(path, where)
        if field.get('secret'):
            raise SystemExit(f'schema/operations.yaml {where}: the data model marks it sensitive already; remove it')
        field['secret'] = True
    for path in not_secrets:
        _, field = lookup(path, f'not_secrets.{path}')
        if field.get('secret'):
            raise SystemExit(f'schema/operations.yaml not_secrets.{path}: the data model marks it sensitive')

    for model_name, model in ir_models.items():
        for field_name, field in model['fields'].items():
            if not field.get('secret'):
                continue
            where = f'{model_name}.{field_name}'
            if field['kind'] not in ('string', 'json'):
                raise SystemExit(f'{where}: only a string or JSON field can be treated as a secret, not {field["kind"]}')
            if field['read_only']:
                # Nothing to write, so nothing write-only: it is only hidden.
                if field.get('response_only'):
                    # Such as a token's plaintext, which NetBox computes once.
                    field['description'] += (
                        ' Sensitive. NetBox returns it only in the response that creates the object, so Terraform '
                        'keeps that value; an imported object has none.'
                    )
                else:
                    field['description'] += ' Sensitive.'
                continue
            if field['write_only']:
                field['attr'] = field['api'] + '_wo'
                field['description'] = field['description'].replace(
                    'Write-only: sent to NetBox but never stored in Terraform state.',
                    f"Write-only: sent to NetBox, never stored in Terraform's plan or state. NetBox calls it "
                    f"`{field['api']}`. Change `{field['attr']}_version` to send a new value.",
                )
                added = [field['attr'], field['attr'] + '_version']
            elif field.get('response_only'):
                # Writable on older versions only, such as a token's plaintext,
                # which NetBox 4.6 lets a client choose and later versions
                # compute; either way it is returned once.
                field['description'] += (
                    ' Sensitive. NetBox returns it only in the response that creates the object, so Terraform '
                    f"keeps that value; an imported object has none. Where NetBox lets it be set, `{field['attr']}_wo` "
                    'sets it without storing it.'
                )
                added = [field['attr'] + '_wo', field['attr'] + '_wo_version']
            else:
                held = ''
                if field.get('sensitive_keys'):
                    held = ', because it can hold secrets: ' + ', '.join(
                        f'the `{key}` for `{backend}`'
                        for backend, keys in field['sensitive_keys'].items() for key in keys
                    )
                field['description'] += (
                    f" Sensitive{held}. NetBox returns it, so Terraform's state holds it; set `{field['attr']}_wo` "
                    'instead to keep it out of state.'
                )
                added = [field['attr'] + '_wo', field['attr'] + '_wo_version']
            taken = [f['attr'] for f in model['fields'].values() if f is not field]
            if any(name in taken for name in added):
                raise SystemExit(f'{where}: {added} collide with existing attributes')

    unclassified = sorted(
        f'{model_name}.{field_name}'
        for model_name, model in ir_models.items()
        for field_name, field in model['fields'].items()
        if SECRET_WORDS & set(field['api'].split('_'))
        and not field.get('secret')
        and f'{model_name}.{field_name}' not in not_secrets
    )
    if unclassified:
        raise SystemExit(
            'these fields look like they may hold secrets, and the data model does not mark them sensitive; '
            'list each under secrets or not_secrets in schema/operations.yaml (see AGENTS.md):\n'
            + '\n'.join(f'  {p}' for p in unclassified)
        )
    return sorted(not_secrets)


def summarise(ir):
    models = ir['models'].values()
    fields = [f for m in models for f in m['fields'].values()]
    kinds = {}
    for f in fields:
        kinds[f['kind']] = kinds.get(f['kind'], 0) + 1
    print(
        f"IR for NetBox {ir['netbox_versions'][0]}–{ir['netbox_versions'][-1]}: "
        f"{sum(1 for m in models if m['resource'])} resources, "
        f"{sum(1 for m in models if m['data_source'])} data sources, "
        f"{sum(1 for m in models if not m['endpoint'])} models without an API endpoint, "
        f"{len(fields)} fields"
    )
    print('  kinds: ' + ', '.join(f'{k} {n}' for k, n in sorted(kinds.items(), key=lambda kv: -kv[1])))
    references = sum(1 for m in models for f in m['fields'].values() if f['kind'] in ('ref', 'ref_set'))
    renamed = [(m['type_name'], f['api'], f['attr']) for m in models for f in m['fields'].values()
               if f['attr'] != f['api'] and f['kind'] not in ('ref', 'ref_set')]
    print(f'  references named with _id or _ids: {references}')
    if renamed:
        print('  renamed for Terraform: ' + ', '.join(f'{t}.{a} -> {b}' for t, a, b in renamed))
    for anomaly in ir['data_model_anomalies']:
        print(f'  data model anomaly: {anomaly}')


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[1])
    parser.add_argument('versions', nargs='*')
    parser.add_argument('--series', help='every version in these minor series, comma-separated, e.g. 4.6,4.7')
    parser.add_argument('--root', type=Path, default=DEFAULT_MODELS_ROOT)
    parser.add_argument('--out', required=True)
    args = parser.parse_args(argv)
    if args.root is None:
        parser.error('give --root or set NETBOX_DATA_MODELS')

    versions = list(args.versions)
    if args.series:
        series = [s.strip() for s in args.series.split(',') if s.strip()]
        versions += [v for v in discover_versions(args.root) if any(v.startswith(s + '.') for s in series)]
    if not versions:
        parser.error('give versions or --series')

    ir = compile_ir(sorted(set(versions), key=parse_version), args.root)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(ir, indent=1, sort_keys=True) + '\n')
    summarise(ir)
    print(f'wrote {out} ({out.stat().st_size / 1024:.0f} KiB)')
    from gen_models import write_from_json
    write_from_json(out)
    return 0


if __name__ == '__main__':
    sys.exit(main())
