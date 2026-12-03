resource "netbox_circuit_group" "dep_1" {
  name = "example-0671"
  slug = "example-0672"
}

resource "netbox_provider" "dep_2" {
  name = "example-0677"
  slug = "example-0678"
}

resource "netbox_circuit_type" "dep_3" {
  name = "example-0680"
  slug = "example-0681"
}

resource "netbox_circuit" "dep_4" {
  cid         = "example-0675"
  provider_id = netbox_provider.dep_2.id
  type_id     = netbox_circuit_type.dep_3.id
}

resource "netbox_circuit_group_assignment" "example" {
  group_id    = netbox_circuit_group.dep_1.id
  member_id   = netbox_circuit.dep_4.id
  member_type = "circuits.circuit"
}
