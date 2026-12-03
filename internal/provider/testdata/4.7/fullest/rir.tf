resource "netbox_owner_group" "dep_1" {
  name = "zzconformance11494"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance11492"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance11497"
  slug = "zzconformance11498"
}

resource "netbox_rir" "subject" {
  comments    = "zzconformance11495"
  description = "zzconformance11490"
  is_private  = false
  name        = "zzconformance11487"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance11488"
  tags        = [netbox_tag.dep_3.name]
}
