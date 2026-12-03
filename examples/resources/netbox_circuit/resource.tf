resource "netbox_provider" "dep_1" {
  name = "example-0543"
  slug = "example-0544"
}

resource "netbox_circuit_type" "dep_2" {
  name = "example-0546"
  slug = "example-0547"
}

resource "netbox_circuit" "example" {
  cid         = "example-0541"
  provider_id = netbox_provider.dep_1.id
  type_id     = netbox_circuit_type.dep_2.id
}
