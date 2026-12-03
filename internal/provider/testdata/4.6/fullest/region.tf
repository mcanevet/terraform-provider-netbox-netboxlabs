resource "netbox_region" "dep_1" {
  name = "zzconformance10306"
  slug = "zzconformance10307"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance10310"
  slug = "zzconformance10311"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance10315"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance10313"
}

resource "netbox_region" "subject" {
  comments    = "zzconformance10316"
  description = "zzconformance10308"
  name        = "zzconformance10303"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_region.dep_1.id
  slug        = "zzconformance10304"
  tags        = [netbox_tag.dep_2.name]
}
