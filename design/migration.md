# Migrating from the community provider

Most people managing NetBox with Terraform today use the community provider,
`e-breuninger/netbox`. Moving to this provider has to keep every object in
NetBox as it is: recreating a device or an allocated address changes its ID,
and everything that refers to it. So migration moves state, not objects, and
`docs/guides/migrating-from-e-breuninger.md` walks practitioners through it.

## State

Most resource types have the same names in both providers, so `terraform state
replace-provider` hands their state straight to this provider. That state is
the community provider's: its attribute names, at its schema versions, 0 for
most resources and up to 3 for a few.

This provider's resources start at schema version 10 (ADR-7's one-way door,
taken once), which keeps every lower version meaning "someone else's state".
Terraform asks the provider to upgrade it, and the upgrader adopts the object
the way an import does: it keeps the NetBox ID and nothing else, and the
refresh that follows reads the object from NetBox. No attribute mapping is
needed for state, because NetBox holds the truth. Had both providers stayed at
version 0, the framework would decode their state as ours, with no chance to
convert it, and a migration made later would have meant bumping every
resource's version for every practitioner.

Tokens show where that stops. NetBox never returns a token's secret after
creating it, so the refresh cannot read it. The community provider's 6.0 keeps
it in state under the same name, `token`, so the upgrader carries over any
secret NetBox returns only on create; from 5.x, which has none, an adopted
token has no `token` in state. Its `version` is the one NetBox holds, and
every token created before NetBox 4.5 is a v1 token. NetBox refuses to change
a version, and a default on a field NetBox fixes at creation applies to a new
object only, so the adopted token keeps version 1 without the configuration
saying so.

Interfaces were the one name that meant different things: 5.x's
`netbox_interface` is a virtual machine interface. NetBox's API names both its
interface endpoints `interfaces`, so this provider's types say whose they are,
`netbox_device_interface` and `netbox_virtual_machine_interface`, as 6.0's do.
No type here shares a name with a different kind of object there, and only
5.x's virtual machine interfaces move.

Renamed types (`netbox_device_front_port` to `netbox_front_port`, the
`netbox_available_*` allocations, the primary-IP resources) move with `moved`
blocks. The provider implements the framework's state mover for exactly the
community types that are renamed into each of its own (`foreignMoves`), keeps
the ID, and for an allocation also keeps where it was allocated from, which
NetBox does not record, so the configuration's `allocate_from` matches.

6.0's `netbox_primary_ip` covers devices and virtual machines, and both
address families, where this provider has a resource for each. A moved block
can name only one, chosen when the configuration is rewritten, so the mover
checks the state against it, reading the parent from the state's ID
(`device/<id>` or `vm/<id>`) and the family from its `ip_address_version`, and
refuses a mismatch naming the resource it belongs in.

## Configuration

`cmd/netbox-migrate` rewrites `.tf` files with `hclwrite`, so comments and
layout survive. There is a mapping for each community release it reads,
`internal/migrate/e-breuninger.yaml` for 5.x and `e-breuninger-6.yaml` for
6.0, chosen by the configuration's version constraint or `-from`. Each holds
only exceptions; everything else follows the community provider's
conventions, which name references with `_id` and `_ids` as this provider
does, checked against this provider's own schema at run time. It rewrites
references along with blocks, writes the moved blocks, and fills in what the
community provider filled in silently: slugs, made from the field the data
model says NetBox's web form fills a slug from, usually the name, and the
handful of defaults it sent that differ from NetBox's. Whatever has no
equivalent is commented out and reported, with the file and line, and so is
each reference to it, where the reference is written. A dropped attribute
whose name this provider also uses, a token's `key`, is called out as a
different attribute, because a reference to it still validates.

Data sources need no state. A single-object lookup this provider's data source
can take keeps its type: by ID, by the natural key, or by any field unique on
its own, such as a site's name or slug. One it cannot, a prefix by its prefix,
becomes a search of the list data source, and references read
`one(...results)`, which fails unless exactly one object matches, as the
community provider's lookups do. An attribute the community provider accepts
but never looked anything up by, such as 5.x's `slug` on a contact, which
NetBox contacts do not have, is dropped in the mapping and commented out with
the reason.

6.0 changed shapes as well as names, and its mapping has forms for them: a
template applied to each item of a list (VLAN ID ranges and choice-set
choices as pairs, a front port's rear-port mappings), a cable side's
`{object_type, ids}` written as terminations, and a note kept beside an
attribute that maps unchanged but means something else, as `tags` does,
taking slugs in 6.0 and names here. A literal list is rewritten item by item,
so the result reads as if written by hand; anything else gets a `for`
expression. `netbox_primary_ip` becomes the resource for its parent and
address family, and where the family cannot be read from the module,
`netbox-migrate` chooses IPv4 and says so, leaving the mover's check to catch
a wrong guess.

## Tests

- `TestEveryResourceAttributeMapped` and `TestEveryDataSourceMapped` hold each
  mapping to a snapshot of the community provider's schema, versions 5.8.0
  and 6.0.1 (`internal/migrate/testdata`): every attribute has a target
  this provider has, or a stated reason it has none, and one a configuration
  can set there maps onto one a configuration can set here.
- `TestMovesAgree` and `TestAllocationsAgree` keep the provider's move table
  and the mappings in step.
- `TestRewrite` compares configurations using every kind of rewrite with their
  golden output, each rewritten with the mapping its version constraint
  chooses.
- `TestAccMigrateFromEBreuninger` does what the guide says against a real
  NetBox, once for each release: it applies a configuration of about 40
  resource types with the community provider, replaces the provider, rewrites
  the configuration, and requires a plan that changes no resource, before and
  after an apply. Each corpus runs on the NetBox versions its release
  supports, 5.8.0 up to 4.6.5 and on 4.7, 6.0 on 4.6.8 to 4.6.10, so the
  nightly run covers both.

The end-to-end test found the gaps the schema alone could not show: slugs,
defaults the community provider sends, a service's port mappings that NetBox
derives (which the data model now records), and a front port's rear port,
which the community provider's 5.8.0 cannot set on NetBox 4.7 at all. 5.8.0
cannot create a token on NetBox 4.6 either, because it sends the token's
plaintext again straight after creating it, so its corpus leaves tokens out
there. The 6.0 corpus feeds both tokens' secrets to another resource, so a
migration that lost one would fail to plan.

## Upgrading the mapping

When the community provider releases a version worth supporting, take a new
snapshot from its `terraform providers schema -json` output
(`python3 tooling/migration_snapshot.py schema.json VERSION`), bump `version` in the
mapping for its major, and let the tests say what changed; a new major gets a
mapping of its own, a snapshot and a corpus. Moving 6.0's mapping from its
third release candidate to 6.0.0 changed nothing but the version: the final
release adds only a read-only `config_context` to devices and virtual
machines, and makes an owner's group optional. 6.0.1 removes nothing, adds
`netbox_virtual_chassis_master`, and gives its data sources NetBox's list
filters under names of its own, such as `site_slug` for NetBox's `site`.
The mapping names each by the parameter 6.0.1 sends, read from its source,
and `TestEveryLookupFilters` requires every lookup to be a filter this
provider takes.
