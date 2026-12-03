resource "netbox_owner_group" "dep_1" {
  name = "zzconformance11140"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance11138"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance11143"
  slug = "zzconformance11144"
}

resource "netbox_tunnel_group" "subject" {
  comments    = "zzconformance11141"
  description = "zzconformance11136"
  name        = "zzconformance11134"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance11135"
  tags        = [netbox_tag.dep_3.name]
}
