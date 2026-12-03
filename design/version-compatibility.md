# Tracking NetBox versions

## What the data says

The premise "a new provider version per NetBox version" is worth testing before
designing around it. `tooling/compat.py` reduces each extracted data model to the
subset a provider actually exposes, then classifies the differences by the semver
bump they force. Across the 18 versions currently extracted:

```
4.6.0 -> 4.6.1: patch (no provider-visible change)
4.6.1 -> 4.6.2: minor (8 change(s), 0 breaking)
4.6.2 -> 4.6.3: minor (4 change(s), 0 breaking)
4.6.3 -> 4.6.4: minor (2 change(s), 0 breaking)
4.6.4 -> 4.6.5: minor (4 change(s), 0 breaking)
4.6.5 -> 4.6.6: minor (4 change(s), 0 breaking)
4.6.6 -> 4.6.7: patch (no provider-visible change)
4.6.7 -> 4.6.8: major (2 change(s), 1 breaking)
4.6.8 -> 4.6.9: minor (2 change(s), 0 breaking)
4.6.9 -> 4.6.10: patch (no provider-visible change)
4.6.10 -> 4.7.0: major (73 change(s), 12 breaking)
4.7.0 -> 4.7.1: minor (11 change(s), 0 breaking)
4.7.1 -> 4.7.2: minor (6 change(s), 0 breaking)
4.7.2 -> 4.7.3: minor (1 change(s), 0 breaking)
4.7.3 -> 4.7.4: minor (1 change(s), 0 breaking)
4.7.4 -> 4.7.5: minor (2 change(s), 0 breaking)
4.7.5 -> 4.7.6: patch (no provider-visible change)
```

Three findings shape everything below.

**A patch release can still break the provider.** One of the thirteen patch bumps
did: `NetBoxScript` stopped being API-managed in 4.6.8, turning a resource into a
data source. One in thirteen is low, but it is not zero, so the supported range
cannot be declared per minor series and assumed safe — each patch release has to
be classified before it is added to the range.

**Most change is additive.** Within the 4.6 series the provider-visible
differences are overwhelmingly new enum values and new read-only fields. A
superset schema covering a whole series is therefore mostly accurate, with a small
set of exceptions that need gating rather than a separate build.

**Minor bumps break less than they appear to.** 4.6.10 to 4.7.0 breaks 12
attributes. Eleven are read-only removals — the `level` depth on ten tree
models, and `EventRule.action_object` — so they break only configurations that
read them. The twelfth is `Token.token`, which a client could send on 4.6 and
which NetBox now generates, returning it once in the create response. An earlier pass also counted
`CircuitTermination.termination_type` and `termination_id` as newly required in
4.7.0; the data model now records them as required on 4.6.x too, which is what
NetBox always enforced. `NetBoxService.ports` and `protocol`, which an earlier pass
counted as removed, are still accepted by the 4.7 API as derived fields: NetBox
moved the data to `port_mappings` and kept the old shape working. The classifier
had been reading model fields only, and the data model records those two under
`api_only_fields`. It reads `response_only_fields` too, the fields responses
carry and no write takes; without them, a field NetBox stops accepting writes to
reads as a removal.

It is also worth noting how the existing provider handles this today — a
hardcoded list, warning only, already stale
([`netbox/provider.go`](https://github.com/e-breuninger/terraform-provider-netbox/blob/e6707a5a765d312359a4bde26b59c4bcd80a6ac8/netbox/provider.go#L408)):

```go
		supportedVersions := []string{"4.3.0", "4.3.2", ... "4.6.4", "4.6.5"}
```

It stops at 4.6.5 while NetBox ships 4.7.2, it is a warning rather than a gate,
and it says nothing about *which* attributes differ. Being maintained by hand,
it drifts — which is the actual problem to solve, not the list's contents.

## The constraint that decides the design

Terraform asks a provider for its schema over RPC (`GetProviderSchema`) *before*
`ConfigureProvider`, so before the provider has credentials or has spoken to
NetBox. A provider therefore cannot return a schema shaped by the version of the
NetBox it is about to talk to. The schema is fixed when the binary is built.

Two further facts constrain the options: one Terraform configuration cannot load
two versions of the same provider source address, and provider version numbers
are what practitioners pin, so spending them on NetBox releases means a provider
bug fix cannot ship without implying a NetBox change.

## ADR-1: Provider version numbers are the provider's own

The provider does not adopt NetBox's version number. Provider `1.4.2` is the
provider's own feature and fix history; the NetBox versions it supports are
declared in metadata and in the docs, as a range.

This is what lets a bug fix ship as `1.4.3` against the same NetBox range, and it
avoids the impossible question of what `4.7.1` of the provider means when it
contains provider fixes that `4.7.1` of NetBox knows nothing about.

## ADR-2: One union across NetBox series; a major only when the union shrinks

Each provider major supports a declared NetBox range, and its schema is the
**union** of every version in that range. Within a major the range only grows:
a new NetBox release, a patch or the next minor series alike, ships as a
provider minor that supports it alongside the versions before it. A major
comes only when the union has to shrink, by dropping old NetBox versions from
the range, or when NetBox changes a field's shape so that one attribute cannot
hold both (ADR-7).

Decided on 20 October 2026, before the first release. The first release
supports NetBox 4.6.0 to 4.7.6. It was to support 4.7 alone; 4.6 was added on
30 October, because the community provider's users run it: its 5.8.0
supports NetBox up to 4.6.5, and its 6.0 supports 4.6.8 to 4.6.10,
so they can migrate without upgrading NetBox first. NetBox 4.8 will ship as a
1.x minor supporting 4.6 to 4.8, and the oldest series will be dropped later,
in a 2.0 with an upgrade guide. NetBox
breaking a field does not break the provider: the field stays in the union,
gated to the versions that have it, so upgrading the provider never breaks a
working configuration, and upgrading NetBox fails a plan by name if the
configuration uses something the new version removed. Across the 18 versions
extracted, NetBox broke the provider-visible surface in two patch releases and
one minor, and the union absorbed all three.

The earlier draft made each NetBox minor series a provider major, as the
community provider does — its five majors each coincided with a NetBox minor
release (3.0, 3.2, 3.3, 4.2, and 4.3). That would have made every practitioner
change their version constraint, and upgrade provider and NetBox together,
roughly three times a year; kept a 4.7 and a 4.8 instance out of one
configuration; and brought a round of partner interoperability testing with
every major. It would not even have lined up with where NetBox breaks, since
two of the three breaks came in patch releases.

The union is generated with `compat.py mask`, which folds every
version's surface into one schema plus per-element version intervals: 148 models
and 1840 fields for the 4.6–4.7 span, 376 KiB of JSON, 27 KiB gzipped. Small
enough to embed in the binary, so no network round trip and no bundled data file.
160 of those fields and 7 of the models are absent from at least one version in
the span, which is the gating workload.

Requiredness is the interesting case. 30 fields are required in some supported
versions and not others, so the union schema marks them `Optional` and the
runtime enforces requiredness for the connected target. That moves an error
Terraform could have raised from schema into provider code, which is the price of
one binary for a range of versions; ADR-3 keeps it at plan time rather than apply
time.

## ADR-3: Version gating happens in `ModifyPlan`, not at apply

`ConfigureProvider` reads `/api/status/`, resolves the NetBox version, and looks
it up in the embedded mask. Because `PlanResourceChange` runs after
`ConfigureProvider`, each resource's `ModifyPlan` can consult the mask and raise
errors while the practitioner is still reading a plan:

- an attribute set in config that the target does not have — error naming the
  version it was removed in, or added in
- an attribute set in config that the target exposes read-only — error from
  `writable_in`, e.g. `ExportTemplate.data_file`, which only became writable in
  4.7.2
- an attribute the target requires that config leaves null — error, recovering
  the requiredness the union schema had to drop
- an enum value outside the target's set, for exhaustive enums only
- a resource type the target does not have, or does not let you write
  (`api_managed_in`) — error on create, while still allowing read and destroy so
  existing state can be unwound

This is the part that makes the union schema acceptable. Without it, every
version mismatch is an apply-time 400 from NetBox with a serialiser error
attached; with it, the failure is a plan-time diagnostic that names the version
and the attribute.

Three behaviours to get right, distinguished by how much the provider knows about
the target:

- **No target at all.** During `terraform validate` there is no configured
  provider and no NetBox to ask, so gating is skipped and only schema-level
  validation applies. A `validate` pass does not imply a clean `plan`.
- **A target outside the range.** A series older than the range, or newer
  than any the provider was built with. `Configure` fails and names the
  provider version to use instead. A hard error, not a warning, because the
  provider knows nothing true about a series it was not built for — a provider
  built for 4.6 alone would offer 4.7 a writable `Token.token` that 4.7 rejects
  — and a warning invites a half-applied run. A new series ships as a minor
  that adds it to the range (ADR-2), so the fix is upgrading the provider.
- **A newer patch in the provider's own series.** NetBox ships 4.7.2 before we
  ship a provider that knows about it. `Configure` treats the target as the
  newest version in the mask and warns that the provider predates it. Failing
  hard here would break every practitioner's Terraform on every NetBox patch
  release until a provider shipped, to guard against something that happened in
  one patch release out of ten. The cost of the warning is that, in that one
  case, the mismatch surfaces as an API error at apply rather than at plan —
  which is exactly how a hand-written provider behaves against an API newer than
  itself.

## ADR-4: Enum validators follow `exhaustive`

The data model marks each enum `exhaustive` and lists what can extend it:

```yaml
CircuitStatusEnum:
  exhaustive: false
  configurable_by:
  - circuits.Circuit.status
```

`exhaustive: false` means the deployment can add values through `FIELD_CHOICES`.
The generator emits a one-of validator only for exhaustive enums; for open ones
it emits none and documents the known values. A provider that validated an open
enum against the values NetBox shipped with would reject a practitioner's own
configured choices, which is a bug no amount of version tracking fixes.

## ADR-5: Release type is computed, not judged

When the data model covers a new NetBox version, CI regenerates the surface and
runs `compat.py classify` against the newest already-supported version. The
verdict picks the release:

| Verdict | Meaning | Release |
| --- | --- | --- |
| `patch` | nothing provider-visible changed | extend the supported range, no schema change |
| `minor` | additions only | new provider minor, widened union |
| `major` | something was removed, narrowed, or became required | new provider major, and a decision |

A `major` verdict blocks automatic release and opens an issue listing the
breaking changes, because the response is a judgement — deprecate the attribute
for a release, or drop it. What is *not* a judgement is whether the change is
breaking at all, and that is the part worth taking away from a human, since it is
the step that gets skipped.

Because classification runs on the provider surface rather than the raw data
model, it does not fire on changes a provider cannot expose. The 4.6.10 to 4.7.0
comparison reports 59 provider-visible differences, a fraction of the raw ones;
what it drops is columns with no API representation, help-text edits, and
`on_delete` changes on private fields.

That filtering is load-bearing for the verdict, not just for readability. On the
first pass this analysis excluded only name-prefixed fields and reported 51
breaking changes at 4.7.0 and a second breaking patch release at 4.6.3. Both were
partly artifacts: the 4.6.3 case was `NetBoxModule.local_context_data`, a `db_only`
column with no API representation, so no provider could ever have exposed it. A
classifier that over-reports breakage is not harmless — it is the thing that
trains people to ignore the verdict.

## ADR-6: Renames are detected through stable IDs, not names

The data model gives models and fields stable IDs. A
field that changes name keeps its ID, so a rename is distinguishable from a
removal plus an addition — the difference between a major bump and a deprecation
with an alias that keeps existing configs planning.

The current classifier compares by name and so reports renames as remove-plus-add,
which is the safe direction to be wrong in: it over-reports breakage rather than
under-reporting it. Adding ID-based matching is a refinement to make once a rename
actually shows up in the extracted series, and the note in `diff_datamodels.py`
about IDs being allocation-order-dependent across parallel extractions needs
resolving first, since matching on an unstable ID would invent renames.

## ADR-7: Each release is the next version of one provider

A hand-maintained provider carries its history in the maintainer's head: they
know `netbox_script` shipped, so when NetBox withdraws it they deprecate it rather
than delete it. A generator has no such memory unless it is given one. Generating
the whole provider at once does not change the fact that it is released as one
continuous version history, and every release is constrained by the ones before
it.

### How practitioners take an upgrade

- **Opt-in.** Version constraints and `.terraform.lock.hcl` pin each workspace;
  nothing changes until someone runs `terraform init -upgrade`.
- **Configuration.** HashiCorp's guidance is that "removals should only ever occur
  in MAJOR version upgrades", preceded by a `DeprecationMessage` in a minor. A
  rename keeps both attributes for a major, guarded by `ExactlyOneOf`, then drops
  the old one.
- **State.** Each resource's schema version is stored in state. A provider that
  advertises a higher version must supply a state upgrader, which Terraform runs
  before planning. Once a newer provider has rewritten state at a higher schema
  version, rolling the provider back fails.
- **Whole resources.** `moved` and `removed` blocks cover renames and retirements.

### What that means for a generated provider

**Within a major, the supported range only grows, so the union only grows.** A
field NetBox removes mid-series stays in the union, gated off for the versions
that lack it, so a removal cannot reach a minor release by construction. That is
how this provider honours "removals only in majors" while tracking an upstream
that removes things in patch releases — a second argument for ADR-2's union,
independent of multi-version support.

It only holds if the mask carries per-version facts. Computing writability from
the newest extraction alone would have deleted `netbox_script` from a minor
release, because NetBox withdrew its writable endpoint in 4.6.8. `api_managed_in`
and `writable_in` now record that.

**Shape changes still need a person.** The union absorbs presence, not shape. An
attribute cannot hold two types, two wire names, or two identities at once, so
`field_type_changed`, `api_name_changed`, `endpoint_changed`, and
`natural_key_changed` stay breaking and block automatic release.

**The gate diffs what we ship, not only what NetBox changed.** `compat.py`
compares data models, but a generator change can break practitioners when NetBox
has not moved: emitting `RequiresReplace` for one of the 11 models with
`immutable_references`, changing how a default is emitted, tightening a validator.
An unexpected replacement is the worst of these in NetBox, where delete-and-create
gives the object a new ID and, for an allocated address, a different address. So
each release commits `internal/ir/models_gen.go`, the values the provider reads:
attributes, types, the facts that decide plan modifiers, defaults, validators
and identity. The release gate classifies the diff of that file against the
last release. `terraform providers schema -json` is not enough by itself,
because it omits plan modifiers and defaults. The full compiled model, which
also carries notes the provider does not read, stays in `build/ir.json` and is
not committed. CI cannot regenerate the Go file, because that needs the data
models; it compiles the committed file and checks the file contains no model
document.

**State upgraders are rare here, and can be generic.** The community provider
needed them for 2 resources across 125 releases, because NetBox holds the truth
and every refresh rewrites state from the API. When a type does change, a
generated upgrader can keep the ID and null the changed attribute for Read to
repopulate, with no per-resource conversion logic. Bumping a schema version is a
one-way door for practitioners, so it is reserved for genuine shape changes.

**Changes of meaning need words.** Where NetBox changes what a field means rather
than whether it exists, no generator can derive the rewrite from two data models,
so each major ships an upgrade guide under `docs/guides/`, which the registry
renders, seeded from the classifier's breaking list. The first draft of this ADR
cited `Service.ports` becoming `port_mappings` as the example, and it was wrong in
an instructive way: the 4.7 API still accepts `ports` and `protocol`, so existing
configuration keeps working. The real 4.6-to-4.7 rewrites are small — `Token.token`
is gone, and circuit terminations must now name their termination.

**Which raised whether a series boundary needs a major at all.** The first draft
of ADR-2 made one, so provider 1.x would refuse NetBox 4.7 and 2.x refuse 4.6,
and upgrading NetBox across a series would stop Terraform for every workspace
until configuration and provider moved together. But the union absorbs exactly
the changes 4.7.0 made: removals stay in the schema gated to the versions that
have them, and requiredness is already enforced per target. A major is only
forced when the union has to shrink — dropping an old NetBox version from the
supported range — or when a shape changes. Spanning series lets practitioners
upgrade the provider before NetBox, manage a mixed fleet from one
configuration, and makes majors rare. ADR-2 now says so.

### 4.7.1 to 4.7.2, concretely

`compat.py` classifies it as minor: export templates gain `auto_sync_enabled`,
`data_file` on export templates becomes writable, and `data_file` on four models
becomes clearable with `null`. It ships as a minor release of the
provider:

- the union gains `auto_sync_enabled`, and `data_file` becomes Optional and
  Computed; the mask marks both as 4.7.2-only
- no schema version bump and no state upgrader, because no type changed
- acceptance tests exercise create and update against 4.7.2, and confirm that
  setting either attribute against 4.7.1 fails at plan

Two populations have to keep working, and both do: practitioners who upgrade the
provider but not NetBox, through gating, and practitioners who upgrade NetBox but
not the provider, through the newest-known-version rule in ADR-3. A change of
this shape can ship without a human, provided the gate is on the emitted contract
and not only on the data model.

### 4.7.2 to 4.7.3, concretely

`compat.py` classifies it as minor: circuit group assignments gain
`custom_fields`. `Circuit.assignments` and `ModuleBay.installed_module` also
change, without breaking anything. NetBox 4.7.2 accepted writes to both and saved
nothing, and 4.7.3 makes them read-only, so the data model moves them from
`api_only_fields` to `response_only_fields`. The provider never offered either
for writing, and it ships as a minor release:

- both attributes stay read-only on every 4.7 release; `assignments` reads as the
  circuit's group assignments
- `custom_fields` on circuit group assignments, and the power feed list's
  `location` and `location_id` filters, are gated to 4.7.3
- no schema version bump and no state upgrader
- the acceptance suite runs against 4.7.3 as the newest supported version

Before the data model recorded response-only fields, the classifier called this
release major, for removing both fields.

## What a practitioner sees

```hcl
terraform {
  required_providers {
    netbox = {
      source  = "netboxlabs/netbox"
      version = "~> 1.4"   # provider's own version; supports NetBox 4.7 and 4.8
    }
  }
}
```

Upgrading NetBox within the range needs no provider change unless a plan
reports a gated attribute. Upgrading to a new NetBox series means upgrading the
provider first, to the minor release that adds the series; the configuration
keeps working against both, so the provider and NetBox can move on different
days. Dropping an old series is a major, with an upgrade guide.

A mixed fleet — NetBox 4.7 and 4.8 instances managed together — works from one
configuration while both are in the range, which they are for the life of a
major. Past that, the limit is Terraform's: `alias` gives several
configurations of one provider version, not several versions, and a
configuration cannot load two versions of one source address. So an instance
left on a series a major has dropped needs its own root module, pinned to the
previous major.
