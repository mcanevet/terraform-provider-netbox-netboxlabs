resource "netbox_provider" "dep_1" {
  name = "zzconformance11888"
  slug = "zzconformance11889"
}

resource "netbox_provider_network" "dep_2" {
  name        = "zzconformance11890"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "zzconformance11892"
  slug = "zzconformance11893"
}

resource "netbox_virtual_circuit" "subject" {
  cid                 = "zzconformance11885"
  provider_network_id = netbox_provider_network.dep_2.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}
