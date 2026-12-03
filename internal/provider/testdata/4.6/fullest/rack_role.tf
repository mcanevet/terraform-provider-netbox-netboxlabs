resource "netbox_owner_group" "dep_1" {
  name = "zzconformance9865"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance9863"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance9868"
  slug = "zzconformance9869"
}

resource "netbox_rack_role" "subject" {
  color       = "002684"
  comments    = "zzconformance9866"
  description = "zzconformance9861"
  name        = "zzconformance9858"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance9859"
  tags        = [netbox_tag.dep_3.name]
}
