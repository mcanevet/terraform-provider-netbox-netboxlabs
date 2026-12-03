resource "netbox_site_group" "dep_1" {
  name = "zzconformance12733"
  slug = "zzconformance12734"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance12737"
  slug = "zzconformance12738"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance12742"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance12740"
}

resource "netbox_site_group" "subject" {
  comments    = "zzconformance12743"
  description = "zzconformance12735"
  name        = "zzconformance12730"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_site_group.dep_1.id
  slug        = "zzconformance12731"
  tags        = [netbox_tag.dep_2.name]
}
