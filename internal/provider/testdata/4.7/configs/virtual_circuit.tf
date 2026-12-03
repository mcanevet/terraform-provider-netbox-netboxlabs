resource "netbox_provider" "dep_1" {
  name = "zzconformance13916"
  slug = "zzconformance13917"
}

resource "netbox_provider_network" "dep_2" {
  name        = "zzconformance13918"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "zzconformance13920"
  slug = "zzconformance13921"
}

resource "netbox_virtual_circuit" "subject" {
  cid                 = "zzconformance13913"
  provider_network_id = netbox_provider_network.dep_2.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}
