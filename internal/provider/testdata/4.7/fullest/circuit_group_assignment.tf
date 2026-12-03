resource "netbox_circuit_group" "dep_1" {
  name = "zzconformance0683"
  slug = "zzconformance0684"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance0689"
  slug = "zzconformance0690"
}

resource "netbox_provider" "dep_3" {
  name = "zzconformance0693"
  slug = "zzconformance0694"
}

resource "netbox_circuit_type" "dep_4" {
  name = "zzconformance0696"
  slug = "zzconformance0697"
}

resource "netbox_circuit" "dep_5" {
  cid         = "zzconformance0691"
  provider_id = netbox_provider.dep_3.id
  type_id     = netbox_circuit_type.dep_4.id
}

resource "netbox_circuit_group_assignment" "subject" {
  group_id    = netbox_circuit_group.dep_1.id
  member_id   = netbox_circuit.dep_5.id
  member_type = "circuits.circuit"
  priority    = "primary"
  tags        = [netbox_tag.dep_2.name]
}
