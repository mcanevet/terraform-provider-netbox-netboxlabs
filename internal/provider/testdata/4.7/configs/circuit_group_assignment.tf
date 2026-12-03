resource "netbox_circuit_group" "dep_1" {
  name = "zzconformance0671"
  slug = "zzconformance0672"
}

resource "netbox_provider" "dep_2" {
  name = "zzconformance0677"
  slug = "zzconformance0678"
}

resource "netbox_circuit_type" "dep_3" {
  name = "zzconformance0680"
  slug = "zzconformance0681"
}

resource "netbox_circuit" "dep_4" {
  cid         = "zzconformance0675"
  provider_id = netbox_provider.dep_2.id
  type_id     = netbox_circuit_type.dep_3.id
}

resource "netbox_circuit_group_assignment" "subject" {
  group_id    = netbox_circuit_group.dep_1.id
  member_id   = netbox_circuit.dep_4.id
  member_type = "circuits.circuit"
}
