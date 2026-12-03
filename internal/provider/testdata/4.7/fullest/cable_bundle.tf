resource "netbox_owner_group" "dep_1" {
  name = "zzconformance0468"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance0466"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance0471"
  slug = "zzconformance0472"
}

resource "netbox_cable_bundle" "subject" {
  comments    = "zzconformance0469"
  description = "zzconformance0464"
  name        = "zzconformance0463"
  owner_id    = netbox_owner.dep_2.id
  tags        = [netbox_tag.dep_3.name]
}
