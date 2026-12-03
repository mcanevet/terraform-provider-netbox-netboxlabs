---
page_title: "Migrating from e-breuninger/netbox"
subcategory: ""
description: |-
  Move a configuration and its state from the community NetBox provider to this one, without recreating anything in NetBox.
---

# Migrating from e-breuninger/netbox

This provider manages the same NetBox objects as the community provider,
`e-breuninger/netbox`, and most resource types keep their names. Migrating is
three steps: `netbox-migrate` rewrites the configuration, Terraform moves the
state, and a plan confirms nothing in NetBox will change. No object is
recreated, so IDs, allocated addresses and everything that refers to them stay
as they are.

## Before you start

- NetBox 4.6 or 4.7, the series this provider supports. On an older NetBox,
  upgrade it to 4.6 first, still with the community provider: its 5.7.0 and
  5.8.0 support NetBox up to 4.6.5, 5.6.2 up to 4.6.3, and 6.0 4.6.8 to
  4.6.10. Migrate there, and upgrade NetBox further with this provider. On
  NetBox 4.6.0 or 4.6.1, see [Known NetBox issues](known-netbox-issues).
- Terraform 1.12 or later, which this provider needs anyway; it covers moving
  state between resource types and write-only secrets such as `password_wo`.
- Go, to run `netbox-migrate` at v0.1.0 or later.
- Commit the configuration, and keep a copy of each workspace's state:
  `terraform state pull > before-migration.tfstate`.

Migrate one root module at a time, with no other applies running against it.

## 1. Rewrite the configuration

From the root module's directory, see what would change, then change it:

```shell
go run github.com/netboxlabs/terraform-provider-netbox/cmd/netbox-migrate@v0.1.0 -check .
go run github.com/netboxlabs/terraform-provider-netbox/cmd/netbox-migrate@v0.1.0 .
```

The community provider's 6.0 changed many resources and attributes, so `netbox-migrate` reads which release the configuration is
written for from its version constraint, and says which it chose. A
configuration with no constraint is read as 5.x; give `-from 6` for a 6.0
one.

`netbox-migrate` rewrites every `.tf` file under the directory, including
local modules:

- `required_providers` points at `netboxlabs/netbox` with `version = ">= 0.1.0"`.
- Resource and data source blocks take this provider's type and attribute
  names, and every reference to them is rewritten to match, including `self`
  in a postcondition and a `local` that holds the object.
- A resource whose type is named differently here gets a `moved` block, in
  `netbox_migration_moved.tf`, so its state follows it.
- Values the community provider filled in for you are written out, so NetBox
  keeps them: a slug generated from the name (from the model, for device and
  rack types), and a few defaults that differ from NetBox's own, such as a
  device role's `vm_role = false`.

It lists everything it could not translate, with the file and line, and
comments out anything this provider has no equivalent for. Finish those by
hand before the next step.

## 2. Move the state

Run the commands `netbox-migrate` prints. For each workspace:

```shell
terraform state replace-provider registry.terraform.io/e-breuninger/netbox registry.terraform.io/netboxlabs/netbox
terraform init -upgrade
```

OpenTofu records a provider under `registry.opentofu.org`, and its command is
`tofu`, so the same state needs:

```shell
tofu state replace-provider registry.opentofu.org/e-breuninger/netbox registry.opentofu.org/netboxlabs/netbox
tofu init -upgrade
```

`netbox-migrate` prints both. Data sources are kept in state, so the command
may move them. If it reports nothing to move, there is nothing to move.

If it listed resources with no equivalent here, also remove them from the
state with `terraform state rm` before planning, or `tofu state rm`; NetBox
keeps the objects.

## 3. Plan

```shell
terraform plan
```

The plan should change nothing in NetBox. Expect to see:

- resources that "have moved" to their new type names;
- outputs that change type, because this provider's IDs are numbers rather
  than strings;
- `netbox_token`'s `key` no longer marked sensitive: on NetBox 4.7 it is a v2
  token's public identifier, not its secret (see Tokens, below).

A real change means NetBox and the configuration disagree. One known case: the
community provider's version 5.8.0 sends NetBox 4.6's `rear_port` fields for a
front port, which NetBox 4.7 ignores, so the plan sets `rear_ports` to restore
the mapping the configuration describes.

Apply once to record the state under this provider. Keep
`netbox_migration_moved.tf` until every workspace that uses the configuration
has applied.

## What changes

**Resource types.** These are named after NetBox's models here. Interfaces
keep 6.0's explicit names, `netbox_device_interface` and
`netbox_virtual_machine_interface`, and so do their primary MAC address
resources.

| Community provider | This provider |
|---|---|
| `netbox_circuit_provider`, `netbox_circuit_provider_network` | `netbox_provider`, `netbox_provider_network` |
| `netbox_interface` (5.x, a virtual machine interface) | `netbox_virtual_machine_interface` |
| `netbox_device_console_port`, `_console_server_port`, `_front_port`, `_rear_port`, `_power_port`, `_power_outlet`, `_module_bay` | the same without `device_` |
| `netbox_ipam_role` | `netbox_role` |
| `netbox_vpn_tunnel`, `_tunnel_group`, `_tunnel_termination` | `netbox_tunnel`, `netbox_tunnel_group`, `netbox_tunnel_termination` |
| `netbox_device_primary_ip`, `netbox_primary_ip` | `netbox_device_primary_ip4` or `_ip6`, `netbox_virtual_machine_primary_ip4` or `_ip6` |
| `netbox_available_ip_address`, `_prefix`, `_vlan` | `netbox_ip_address`, `netbox_prefix`, `netbox_vlan` with `allocate_from` |

**Attributes** carry NetBox's names, and references keep the community
provider's `_id` and `_ids`: `site_id` stays `site_id`, while a reference
named after its target type takes NetBox's field name, so a cluster's
`cluster_type_id` becomes `type_id`. `color_hex` becomes `color`, `timezone`
becomes `time_zone`, and `memory_mb` becomes `memory`. Where NetBox models a
choice of object, so does this provider: a prefix's `site_id` becomes
`scope_type = "dcim.site"` and `scope_id`, and an IP address's
`device_interface_id` becomes `assigned_object_type` and `assigned_object_id`.

**Secrets** follow Terraform's write-only convention: a user's `password` is
`password_wo`, which Terraform never stores. Add `password_wo_version` and
change it whenever you change the password.

**Tokens.** In 5.x, the community provider's `key` was a token's secret,
chosen in the configuration. On NetBox 4.6 and 4.7, `key` is a v2 token's
public identifier, which NetBox chooses and ignores when sent, so
`netbox-migrate` comments `key` out and flags each reference to it. Nothing
happens to the token in NetBox, and its `version`, read from NetBox, says
which kind it is:

- A v1 token, which every token created before NetBox 4.5 is, still
  authenticates with the key it was created with, sent as `Token <key>`, until
  NetBox 5.0 removes v1 tokens. It keeps `version = 1` here. Keep using the
  value your configuration gave it.
- A v2 token has a secret NetBox generated. The community provider sends
  `key`, which NetBox 4.6 and 4.7 ignore, and does not read the secret NetBox
  returns, so nobody has it. Replace the token to get one whose secret
  Terraform keeps; see [API tokens](api-tokens).

6.0 names the secret `token`, as this provider does, and keeps the one NetBox
returned in state. The migration carries it over, so references to it keep
working.

**Custom fields** are JSON: `custom_fields = { owner = "network" }` becomes
`custom_fields = jsonencode({ owner = "network" })`. The community provider
sent every value as a string; give a number, boolean or other non-text custom
field its value in that type.

**Data sources** look an object up by its ID, or by fields that identify it,
such as a site's name or slug. One that looks an object up by anything else,
such as a prefix by its prefix, which NetBox does not keep unique, becomes a
search of the list data source, and references read
`one(data.netbox_prefixes.example.results)`. Like the community provider's
lookups, that fails unless exactly one object matches. The search uses
NetBox's names for 6.0.1's lookups by a related object, so a device's
`site_slug` becomes the filter `site`.
A plural data source's `filter` blocks, or in 6.0 its list of `{ name, value }`
filters, become a `filters` map, and `name_regex` a `name__regex` filter. The
results are always `results`.

**From 6.0.** Besides its renames, 6.0 changed these shapes, which `netbox-migrate` translates:

- `netbox_primary_ip` becomes the resource for its parent and address family,
  such as `netbox_device_primary_ip4` for a device's IPv4 address. The family
  is read from the IP address where the module gives it; otherwise
  `netbox-migrate` chooses IPv4 and says so. If that is wrong, the plan fails
  naming the resource to use instead: change the type in the configuration
  and in `netbox_migration_moved.tf`.
- A cable's `a_side` and `b_side` become `a_terminations` and
  `b_terminations`, one `{ object_type, object_id }` per termination.
- A VLAN group's `vid_ranges` and a choice set's `extra_choices` are lists of
  pairs, such as `[[100, 199]]`, and a front port's `rear_ports` name the rear
  port `rear_port` rather than `rear_port_id`.
- Tags are set by name here, as in 5.x, and by slug in 6.0. `netbox-migrate`
  keeps the expression and notes it; where a tag's name differs from its slug,
  write the name.

**No equivalent.** `netbox_device_tag`: list the tag in the device's `tags`.
The `netbox_device_render_config` and `netbox_available_prefix` data sources:
use NetBox's API, or `allocate_from` to have NetBox choose a prefix. 6.0's
`netbox_supported_versions` data source: this provider refuses a NetBox
version it does not support when it connects.

## How it works

This provider's resources store their state at schema version 10, and the
community provider's at 0 to 3. After `replace-provider`, Terraform asks this
provider to upgrade that older state, and it adopts each object the way an
import does: it keeps the NetBox ID, and the refresh reads everything else
from NetBox. For renamed types, the `moved` blocks hand the state over the same
way, and an allocation keeps the record of where it was allocated from.

`netbox-migrate` maps every resource, attribute, data source and lookup in
the community provider's versions 5.8.0 and 6.0.1, and so 6.0.0, whose
attributes 6.0.1 keeps. For each, an end-to-end
test applies a configuration of about 40 resource types with that version, on
a NetBox version it supports, migrates it, and requires an empty plan.
