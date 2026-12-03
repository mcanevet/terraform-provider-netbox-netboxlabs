resource "netbox_owner_group" "dep_1" {
  name = "zzconformance0825"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance0823"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance0828"
  slug = "zzconformance0829"
}

resource "netbox_circuit_type" "subject" {
  color       = "000334"
  comments    = "zzconformance0826"
  description = "zzconformance0821"
  name        = "zzconformance0818"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance0819"
  tags        = [netbox_tag.dep_3.name]
}
