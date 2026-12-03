resource "netbox_owner_group" "dep_1" {
  name = "zzconformance1008"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance1006"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance1011"
  slug = "zzconformance1012"
}

resource "netbox_cluster_type" "subject" {
  comments    = "zzconformance1009"
  description = "zzconformance1004"
  name        = "zzconformance1002"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance1003"
  tags        = [netbox_tag.dep_3.name]
}
