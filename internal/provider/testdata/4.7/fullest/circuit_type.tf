resource "netbox_owner_group" "dep_1" {
  name = "zzconformance0842"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance0840"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance0845"
  slug = "zzconformance0846"
}

resource "netbox_circuit_type" "subject" {
  color       = "000345"
  comments    = "zzconformance0843"
  description = "zzconformance0838"
  name        = "zzconformance0835"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance0836"
  tags        = [netbox_tag.dep_3.name]
}
