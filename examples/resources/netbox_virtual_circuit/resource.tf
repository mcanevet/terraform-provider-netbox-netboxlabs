resource "netbox_provider" "dep_1" {
  name = "example-13916"
  slug = "example-13917"
}

resource "netbox_provider_network" "dep_2" {
  name        = "example-13918"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "example-13920"
  slug = "example-13921"
}

resource "netbox_virtual_circuit" "example" {
  cid                 = "example-13913"
  provider_network_id = netbox_provider_network.dep_2.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}
