resource "netbox_circuit_group" "dep_1" {
  name = "zzconformance0666"
  slug = "zzconformance0667"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance0672"
  slug = "zzconformance0673"
}

resource "netbox_provider" "dep_3" {
  name = "zzconformance0676"
  slug = "zzconformance0677"
}

resource "netbox_circuit_type" "dep_4" {
  name = "zzconformance0679"
  slug = "zzconformance0680"
}

resource "netbox_circuit" "dep_5" {
  cid         = "zzconformance0674"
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
