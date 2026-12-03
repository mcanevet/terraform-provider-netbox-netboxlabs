resource "netbox_owner_group" "dep_1" {
  name = "zzconformance11875"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance11873"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance11878"
  slug = "zzconformance11879"
}

resource "netbox_rack_role" "subject" {
  color       = "002e5e"
  comments    = "zzconformance11876"
  description = "zzconformance11871"
  name        = "zzconformance11868"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance11869"
  tags        = [netbox_tag.dep_3.name]
}
