resource "netbox_owner_group" "dep_1" {
  name = "zzconformance12098"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance12096"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance12101"
  slug = "zzconformance12102"
}

resource "netbox_virtual_circuit_type" "subject" {
  color       = "002f3d"
  comments    = "zzconformance12099"
  description = "zzconformance12094"
  name        = "zzconformance12091"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance12092"
  tags        = [netbox_tag.dep_3.name]
}
