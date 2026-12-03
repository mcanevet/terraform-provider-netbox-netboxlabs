resource "netbox_owner_group" "dep_1" {
  name = "zzconformance0953"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance0951"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance0956"
  slug = "zzconformance0957"
}

resource "netbox_cluster_group" "subject" {
  comments    = "zzconformance0954"
  description = "zzconformance0949"
  name        = "zzconformance0947"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance0948"
  tags        = [netbox_tag.dep_3.name]
}
