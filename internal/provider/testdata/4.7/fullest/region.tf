resource "netbox_region" "dep_1" {
  name = "zzconformance12322"
  slug = "zzconformance12323"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance12326"
  slug = "zzconformance12327"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance12331"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance12329"
}

resource "netbox_region" "subject" {
  comments    = "zzconformance12332"
  description = "zzconformance12324"
  name        = "zzconformance12319"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_region.dep_1.id
  slug        = "zzconformance12320"
  tags        = [netbox_tag.dep_2.name]
}
