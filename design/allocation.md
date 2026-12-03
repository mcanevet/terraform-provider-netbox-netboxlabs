# Allocating operations ("next available IP")

## The problem

Terraform's model is that configuration declares a desired state and the
provider makes reality match it. `POST /api/ipam/prefixes/42/available-ips/` does
not fit: the practitioner cannot name the thing they want, because choosing it is
the server's job. Three consequences follow, and they need separate answers.

**The value cannot be known at plan time.** Whatever address gets allocated is
unknown until apply, so it and everything derived from it render as `(known after
apply)`. This one cannot be designed away, only contained.

**Allocation is not idempotent, but Terraform will retry.** Calling the endpoint
twice yields two addresses. Terraform calls Create when it believes no object
exists — which includes the case where an object *does* exist because a previous
apply created it and then failed before the state was written. Naively wiring
Create to the allocation endpoint leaks an address on every interrupted apply,
and the leak is invisible: the address is consumed in NetBox and referenced by
nothing.

**Re-allocation and drift are the same event.** If the address is deleted outside
Terraform, the honest repair is to allocate another one — but that is a *different
address*, so anything that consumed the old one has to change too.

## What the existing provider does

`e-breuninger/terraform-provider-netbox` has a separate
`netbox_available_ip_address` resource. Its Create allocates and then calls
Update to apply the remaining attributes
([`netbox/resource_netbox_available_ip_address.go`](https://github.com/e-breuninger/terraform-provider-netbox/blob/e6707a5a765d312359a4bde26b59c4bcd80a6ac8/netbox/resource_netbox_available_ip_address.go#L149-L153)):

```go
		// Since we generated the ip_address, set that now
		d.SetId(strconv.FormatInt(res.Payload[0].ID, 10))
		d.Set("ip_address", *res.Payload[0].Address)
	}
	return resourceNetboxAvailableIPAddressUpdate(d, m)
```

Three problems worth not reproducing:

1. **Create is two round trips.** Between them the address exists with default
   status, no tenant, and no tags. If the Update fails, the apply fails with an
   address allocated and, depending on when the failure lands, possibly not
   recorded in state.
2. **Two resource types write the same table.** `netbox_ip_address` and
   `netbox_available_ip_address` both manage `ipam.ipaddress`, both accept an
   import ID of the same shape, and nothing stops the same address being managed
   by one of each in two workspaces.
3. **No recovery path.** An allocation interrupted before the state write is
   simply lost.

## Design

### One resource per model; allocation is an alternative Create path

The data model has one `NetBoxIPAddress`, so the provider gets one
`netbox_ip_address`. Rather than a parallel resource type, the generated resource
gains a mutually-exclusive input: set `address` to state what you want, or set
`allocate_from` to have NetBox choose.

```hcl
resource "netbox_ip_address" "explicit" {
  address = "10.0.0.5/24"
  status  = "active"
}

resource "netbox_ip_address" "allocated" {
  allocate_from = { prefix = netbox_prefix.mgmt.id }
  status        = "active"
  tenant        = netbox_tenant.acme.id
  # address is unknown until apply
}
```

Implemented for the four models NetBox can allocate, from five endpoints:

| Resource | `allocate_from` | Chooses | Inherits from the source |
| --- | --- | --- | --- |
| `netbox_ip_address` | `prefix` or `ip_range`, optional `prefix_length` | `address` | `vrf` |
| `netbox_prefix` | `prefix`, required `prefix_length` | `prefix` | `vrf` |
| `netbox_vlan` | `vlan_group` | `vid` | `group` |
| `netbox_asn` | `asn_range` | `asn` | `rir` |

The chosen field and the inherited ones are `Optional + Computed` in the schema,
but the resource's plan only treats them as NetBox's while `allocate_from` is
set: unknown on create, then kept. Without `allocate_from` they behave exactly
as they would on a plain resource, so removing `vrf` from an explicit address
still clears it and a missing `address` is still a plan-time error. Setting both
`address` and `allocate_from` is a validation error.

The inherited fields exist because NetBox's `prep_object_data` overwrites them:
an allocated address takes its prefix's VRF whatever the request said. The
plugin framework treats a value that differs from the plan as an error, so a
plain `Optional` `vrf` would fail every allocation from a prefix in a VRF. A
configured value that NetBox overwrites is reported as such, naming the reason.

This keeps the resource-to-model mapping one-to-one, so an object cannot be
managed by two different resource types, and allocated and explicit objects
support exactly the same attribute set.

### Create is a single call

NetBox's allocation POST validates the request with the model's full serialiser,
so the whole payload goes in the allocating request and the object is created
once, correct, in one server-side transaction. No create-then-update window.

Exhaustion is a 409 with `Insufficient resources are available to satisfy the
request` (NetBox 4.7 `ipam/api/views.py`, `AvailableObjectsView.post`), which
the provider reports as "Nothing left to allocate" against `allocate_from`.

### A claim key makes allocation recoverable

**Not implemented yet.** 0.1.0 behaves as the `none` strategy: an apply
interrupted after NetBox allocated but before Terraform recorded the object
leaves that object in NetBox, unmanaged. The provider never retries an
allocation after a 5xx or a dropped connection for the same reason, since the
retry would allocate a second object.

The leak in "allocate, then crash" is only fixable if an allocated object can be
recognised as *this resource's* allocation on the next run. So the provider
writes a claim marker into the object at allocation time, derived from the
resource's Terraform address plus the workspace identity — stable across applies,
distinct per resource instance.

Create then becomes:

1. Look up an existing object carrying this claim marker.
2. If found, adopt it: record its ID in state and reconcile its attributes.
3. Otherwise allocate, writing the marker as part of the same POST.

Step 1 turns the crash case from a silent leak into a no-op, and makes recovery
from a destroyed state file possible rather than requiring a manual audit of
which addresses Terraform used to own.

Claim markers are opt-in, because storing one requires somewhere to put it.
`schema/operations.yaml` declares two strategies: a custom field, which NetBox
can filter on server-side and is the one to prefer, and a description suffix,
which needs no NetBox setup but scans. The provider verifies the custom field
exists at Configure time rather than creating it silently — a provider that
mutates a NetBox instance's schema on startup is a worse surprise than an error
message.

### Lifecycle

| Event | Behaviour |
| --- | --- |
| Read, object present | Refresh all attributes, including `address`. |
| Read, object 404s | Remove from state. Terraform plans a create, which allocates a new address and shows it as such. |
| `allocate_from` changes | Replace. A different prefix means a different address. |
| `allocate_from` added to an imported object, or removed | No replacement; the object stays as it is. Removing it means `address` must be set. |
| Other attributes change | In-place `PATCH`. Allocation is not re-run. |
| `address` drifts server-side | Reported as drift, which is honest: someone renumbered the object out of band. |
| Delete | `DELETE` the object, which returns the address to the pool. |

Replacement only when an existing `allocate_from` changes is what keeps an
imported address from being re-allocated: the community provider forces
replacement on import ([e-breuninger/terraform-provider-netbox#861](https://github.com/e-breuninger/terraform-provider-netbox/issues/861)).
`TestAccAllocationAdoption` imports an allocated address alongside
`allocate_from` and requires an in-place update.

The row that matters is the second one. It is tempting to have Read
transparently re-allocate so the resource "heals", but that hides the fact that a
value other configurations depend on has changed. Removing it from state and
letting the plan show a create is the behaviour that shows up in review.

### Concurrency

NetBox serialises these endpoints with a Postgres advisory lock per pool, so two
parallel applies cannot be handed the same address. The provider therefore does
*not* need its own cross-process locking, and must not try — a client-side mutex
would only cover one process.

This is a load-bearing assumption about server behaviour, so
`TestAccAllocationExhausted` allocates three addresses in parallel from a /30
with two free, and requires the third to fail; duplicates would let all three
succeed. It runs against each supported NetBox version rather than trusted.

What the lock does not fix is queueing: enough parallel requests for one prefix
and the wait exceeds the HTTP timeout, turning a slow apply into a failed one.
`request_timeout` raises the limit. Retrying is limited to 429, when NetBox
refused the request outright; exhaustion is deterministic and never retried.

For bulk allocation, the endpoint accepts a list and returns that many objects in
one locked transaction. That is the only way to get N addresses atomically.
**Not implemented yet**: `quantity` would make one resource own several objects,
which needs its own design, and `count` with `allocate_from` already gives N
addresses, though not atomically.

### Plan-time unknowns

Nothing makes the address known before apply, so the design limits the blast
radius instead:

- Only `address` and `id` are unknown. Everything the practitioner set stays
  known, so a plan touching an allocated address does not cascade into
  `(known after apply)` across unrelated attributes.
- Allocated values must not feed `for_each` keys or `count`. This is documented
  per resource, because the failure is an unhelpful core error about unknown
  values rather than anything provider-specific.
- A `netbox_available_ip_addresses` *data source* is deliberately **not**
  offered as a way to pick an address to then create. Reading the free list and
  creating from it is a race that the allocation endpoint exists to prevent, and
  offering it invites exactly the bug that endpoint solves.

### Why this is declared, not hand-written

`available-ips` is not alone: prefixes, VLANs, and ASNs have the same shape —
POST to a container, server picks, object comes back created. They differ in the
container, the attribute allocated, whether a size argument is required, and
whether bulk is supported.

So the pattern is declared once in `schema/operations.yaml` and the generator
emits all four from one runtime, which is why "next IP" needs no special case in
the generator. The data model cannot supply this file: these endpoints are not
part of NetBox's persistent state. Searching the 4.7.2 data model for
`available` confirms it — every hit is an enum value, the `available_power` field,
or prose in a help string, and none is an endpoint. That boundary is the right one
and should stay: the data model describes state, this overlay describes
operations over it.
