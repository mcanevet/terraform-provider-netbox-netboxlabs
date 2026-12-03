resource "netbox_site_group" "dep_1" {
  name = "zzconformance10737"
  slug = "zzconformance10738"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance10741"
  slug = "zzconformance10742"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance10746"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance10744"
}

resource "netbox_site_group" "subject" {
  comments    = "zzconformance10747"
  description = "zzconformance10739"
  name        = "zzconformance10734"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_site_group.dep_1.id
  slug        = "zzconformance10735"
  tags        = [netbox_tag.dep_2.name]
}
