# Architecture

## Scope

This project generates a Terraform provider for NetBox from a declarative,
machine-readable description of NetBox's data model, one per NetBox version.
Producing that description is a separate concern; this project consumes it and
owns everything downstream. Where a gap appears, the first question is whether
it belongs in the data model or is provider concern that belongs in an overlay.

## Pipeline

```
data models                   this project                        artifact
─────────────────             ────────────                        ────────
  4.6.0/4.6.0.yaml  ──┐
  ...                 ├──▶  tooling/compat.py  ──▶ build/compat.json ──┐
  4.7.6/4.7.6.yaml  ──┘     surface + classify      (version mask)     │
                                    │                                  ├──▶ provider
                                    ▼                                  │     binary
                            release type verdict                        │
                            (patch / minor / major)                     │
                                                                        │
schema/operations.yaml ─────────────────────────────────────────────────┘
  allocators and attachments
  (declared, not extracted)
```

Three inputs, because the extracted model alone is not sufficient:

1. **The extracted data models.** One per NetBox version. The source of truth for
   every resource, attribute, type, enum, relationship, and natural key.
2. **`schema/operations.yaml`.** NetBox endpoints that are operations over state
   rather than state itself — `available-ips` and its siblings, which become
   `allocate_from` — the references NetBox's validation makes cyclic, which
   become attachment resources: a device's primary IP must be on one of the
   device's own interfaces, so the device cannot name it when it is created —
   and the secrets the provider treats as such beyond the ones the data model
   marks. None is in the extracted model, by design, and declaring them keeps
   the generator free of per-endpoint special cases. The compiler checks every
   name in the file against the data model. See [allocation](allocation.md)
   and [secrets](secrets.md).
3. **`build/compat.json`.** Generated, not authored: the union schema and version
   intervals that let one binary serve a range of NetBox versions. See
   [version compatibility](version-compatibility.md).

Every resource is also a list resource for Terraform Search (`terraform query`),
generated from the same list endpoint and filters as its list data source, and
returning the identity Terraform needs to generate import blocks. A
configuration written for the community provider moves across with
`netbox-migrate`; see [migration](migration.md).

## What the data model gives the generator

Beyond field names and types, the extracted model carries annotations that decide
provider behaviour directly. The ones that matter most:

| Annotation | Provider consequence |
| --- | --- |
| `endpoint` | REST path for the resource's CRUD, e.g. `ipam.ip_addresses` |
| `api_managed: false` | Data source only — NetBox exposes no writable endpoint (15 models) |
| `db_only: true` | Omit entirely — the column has no API representation (94 fields) |
| `api_name` | Wire name and Terraform attribute name where it differs (111 fields) |
| `read_only: true` | `Computed`, never sent on write (396 fields) |
| `required` | `Required` vs `Optional`, subject to version gating |
| `allow_null` / `allow_blank` | How a value is cleared — see below |
| `natural_key_fields` | Import addressing and duplicate detection |
| `enums[].exhaustive` | Whether to emit a one-of validator at all |
| `validators` | Plan-time bounds, regex, forbidden-regex and length checks |
| `api_mapping.polymorphic` | Generic foreign keys as a type/id attribute pair |
| `api_only_fields` | Attributes with no model column, typed, with `on_write` deciding writable, write-only on create, or read-only |
| `response_only_fields` | Read-only attributes that responses carry and no write takes; a sensitive one, a token's plaintext, keeps the value from the response that created it |
| `normalisation` | NetBox's write steps, applied to a configured value before comparing it with NetBox's |
| `supplied_by_netbox` | Optional and computed; a replaced configured value is reported after the write; with `when_sent`, unknown in a plan that changes the fields it is filled from |
| `sensitive` / `sensitive_keys` | A secret: sensitive, with HashiCorp's write-only form (see [secrets](secrets.md)) |
| `read_only_on_update` / `immutable_references` | A change replaces the object, which NetBox would ignore or refuse. A default applies to a new object only, so an imported one keeps the value it was created with |
| `on_create_creates` | Components created alongside, documented on the model's page |
| `filters` / `filters_extensible_by` | What a list data source accepts, checked at plan time because NetBox ignores an unknown filter and returns everything; natural-key lookups only where NetBox filters |
| `api_type: file` | A multipart upload: the attribute is a local path, with the URL NetBox serves it from and the file's hash beside it |
| `endpoint_operations` | A resource only where NetBox creates, reads, updates and deletes; a data source only where it reads, a list data source only where it lists |
| `on_delete` / `on_delete_cascades` | Documented deletion side effects |
| `validation_rules` | Cross-field checks Terraform can apply before the API does; `refuses_when` on an unset field fails the plan that would create the object without it, unless it sets the fields NetBox fills it from |

Two exclusions are deliberate. `db_only` fields are Django columns with no API
representation — the denormalised copies of related values (`_region`,
`_abs_length`) plus others that are not name-prefixed, such as
`NetBoxCircuitTermination.cable_positions`. A consumer generating DDL needs those
columns; one generating an API client must leave them out, and we are the
latter. And `created`/`last_updated` are
server-owned, so they are `Computed` regardless of how the model reports them.

Names follow NetBox, with two rules on top. A reference ends in `_id`, or
`_ids` for a set, so a site's `region` is `region_id` and an interface's
`tagged_vlans` is `tagged_vlan_ids`: the convention across Terraform
providers, the community provider's before ours, and NetBox's own ID filters.
Secrets take HashiCorp's `_wo` forms (see [secrets](secrets.md)). Resource
types are NetBox's model names.

## Clearing a value

NetBox is not consistent about how a previously-set value is removed, and the data
model now says so per field. On `NetBoxIPAddress`: `description` accepts `""` but
not `null`, `vrf` and `role` accept `null`, and `status` accepts neither because it
has a default. Across the whole model, 460 fields clear with `null`, 282 with an
empty string, and 1098 cannot be cleared at all.

This matters because guessing wrong fails in two ways, one of them silent: NetBox
either rejects the write, or accepts and ignores it, leaving Terraform with a diff
that never converges. The existing provider handles it with a hand-maintained
boolean per call site and a comment wishing the information were available
([`netbox/util.go`](https://github.com/e-breuninger/terraform-provider-netbox/blob/e6707a5a765d312359a4bde26b59c4bcd80a6ac8/netbox/util.go#L81-L90)):

```go
func getOptionalStr(d *schema.ResourceData, key string, useSpace bool) string {
	strVal := ""
	// check if key is set
	strValInterface, ok := d.GetOk(key)
	if ok || d.HasChange(key) {
		if !ok && useSpace {
			// Setting an space string deletes the value
			// Ideally we would have the ability to determine if a struct value was set to the zero-value or not
			// The API often supports setting null to clear a value, but this is a Go/Swagger limitation
			strVal = " "
```

`compat.py` folds `allow_null` and `allow_blank` into a single `clear_with` verdict
per field, so the generated update path is derived rather than decided per call
site. Six fields' clear semantics differ across the supported versions, so the
verdict is recorded per version in the mask and the update path follows the
connected target.

`TestAccClearing` checks the verdicts against NetBox. It creates each resource
with every optional field the fixture factory can set together, its fullest
write, then leaves those fields out, and requires the plan after each apply to
be empty: NetBox has to clear each one, or restore its default. A field NetBox
offers no way to clear stays, since the provider refuses to plan its removal,
and so does one NetBox fills in itself. On NetBox 4.7.6, 128 resources clear
every such field.

## Generation strategy

Every model is generated from the first run. The generator's work scales with
the field types it has to map, not with the number of models, and the
distribution is steep: across the 4.7 series, the 139 models with an endpoint
carry 1,778 provider-visible fields of 27 distinct types. The 14 types that four
representative models need (site, prefix, IP address, device) already generate
115 of the 139 models completely, and the other 13 types appear on 30 fields
between them. Starting with a subset of models would save almost none of the work
and hide most of what goes wrong.

Nothing is skipped. A field missing from the provider makes it narrower than
NetBox's API, and there is no need: the type vocabulary is closed at 27 types,
and every one has a
faithful mapping. If an extraction introduces a type the generator does not know,
generation stops and lists every field that uses it. The coverage report lists
quality rather than omission — approximate mappings, fields NetBox rewrites on
write, models without fixtures, failing acceptance tests — and decides what to
fix next.

What generation gets wrong is behaviour the data model does not record, more than
types it cannot map: values NetBox fills in itself, rewrites on write, or creates
alongside an object. Running every model's acceptance test is what finds them,
and each one found goes upstream, because the fix belongs in the data model.
The first full run found six such gaps, and later runs found more: image columns
that take an upload, the filters each list endpoint accepts, an endpoint that
cannot read back or delete what it creates, secrets, and the fields responses
carry that no write takes, and a token's secret, which NetBox 4.6 takes only
when creating the token. The data model now records all of them.
`schema/overrides.yaml` holds observed behaviour in the data model's own keys
only until the data model records it. It currently records that NetBox 4.7.6
still sets a user's `last_login` on login, which that version's data model
misses.

The boundary that matters is the first release, not the first generation. Until
then, changing a generator decision means regenerating, which costs nothing.
After it, practitioners hold state and identity shaped by those decisions, and
the same change becomes a migration.

## Documentation

The registry requires an `index.md` and a page for every resource, data source
and function, and a page per list resource: 551 pages for the 4.6 and 4.7
series, plus three guides, generated by `tfplugindocs` from the
schema descriptions the generator emits. Terse is the default rather than a
choice. Three quarters of the field descriptions in the data model restate the
field name, model descriptions run to one to three words, and some help text
describes NetBox's web form rather than its API — "A comma-separated list of
tags", on a field the API takes as a list of objects. So pages are assembled from the
facts the data model does carry, and prose is linked rather than copied:

- **Each page** opens with the model's one-line description and a link to its
  page in the NetBox docs, derived from the content type (`ipam.ipaddress` →
  `netboxlabs.com/docs/netbox/models/ipam/ipaddress/`). That is where the
  explanatory prose lives, and it stays current without us.
- **Attribute descriptions** use NetBox's help text where it describes the API, a
  shared description for the eight most common fields (about half of all fields),
  and a description derived from the type for references and enums. Roughly 280
  fields, 15%, stay as terse as their names, which for `slug` or `color` is
  enough.
- **Derived notes** carry what only this generator knows: the NetBox versions an
  attribute exists in, how it is cleared, whether it is read-only, its default and
  bounds, how NetBox rewrites it on write, and when NetBox fills it in or replaces
  it — `rack.width` says the rack type wins.
- **The example** on each resource page is the minimal configuration its
  acceptance test applies, recorded against a live NetBox, so every example is
  exercised nightly and cannot rot.
- **Import** instructions come from the identity schema, which is the numeric
  `id`.
- **Sidebar grouping** follows the content type's app, giving ten subcategories
  from DCIM (56 models) down to wireless (3). 550 ungrouped pages are not
  navigable.

`tfplugindocs validate` runs in CI alongside the acceptance tests.

## The two hard problems

Both were flagged up front as the things that would bite. Neither is solved by
the generator getting cleverer; each needed a design decision recorded.

**Allocating operations.** "Next available IP" is imperative, non-idempotent, and
unknowable at plan time. The answer is one resource per model with allocation as
an alternative Create path and a single atomic allocating call carrying the full
payload, both built. A claim marker written into NetBox, so an interrupted apply
can be recovered instead of leaking an address, is designed but not built yet.
[Full design](allocation.md).

**NetBox version churn.** Measured rather than assumed: one of ten patch releases
carried a provider-breaking change, so the supported range cannot be declared per
minor series and left unchecked. The answer is provider versions that are the
provider's own, one union schema across NetBox series with a major only when it
shrinks, plan-time
gating in `ModifyPlan` against an embedded version mask, and a computed release
verdict so nobody hand-maintains a compatibility list.
[Full design](version-compatibility.md).

## Layout

```
main.go                      provider server
internal/ir/                 the model as Go values (models_gen.go, committed) and its types
internal/provider/           one generic resource, data source, list data source,
                             list resource and attachment resource, value
                             mapping, version gating, and the tests
internal/provider/testdata/  acceptance fixtures for each NetBox series, recorded
                             against a live NetBox of the series' newest release:
                             configs/ the least write, fullest/ the fullest
internal/client/             NetBox REST client
internal/migrate/            netbox-migrate's mappings from the community
                             provider's 5.8.0 and 6.0, and the corpora its
                             end-to-end test applies with each
cmd/netbox-migrate/          rewrites a community provider configuration
schema/operations.yaml       allocators, attachments and secrets the data model
                             cannot express
schema/overrides.yaml        observed NetBox behaviour the data model lacks, with evidence
tooling/compile_ir.py        data models -> build/ir.json (not committed)
tooling/gen_models.py        build/ir.json -> internal/ir/models_gen.go
tooling/fixtures.py          recorded writes -> acceptance configs
tooling/docs.py              examples/ and docs/ via tfplugindocs
tooling/coverage.py          acceptance results -> COVERAGE.md
tooling/compat.py            change classification between NetBox versions
tooling/migration_snapshot.py  the community provider's schema, for migrate's tests
testing/netbox.sh            disposable NetBox for the acceptance tests
design/                      design decisions, with the reasoning and the evidence
docs/, examples/             registry documentation (generated)
build/, repos/               scratch output and local clones (gitignored)
```
