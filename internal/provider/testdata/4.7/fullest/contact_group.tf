resource "netbox_contact_group" "dep_1" {
  name = "zzconformance2096"
  slug = "zzconformance2097"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance2100"
  slug = "zzconformance2101"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance2105"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance2103"
}

resource "netbox_contact_group" "subject" {
  comments    = "zzconformance2106"
  description = "zzconformance2098"
  name        = "zzconformance2093"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_contact_group.dep_1.id
  slug        = "zzconformance2094"
  tags        = [netbox_tag.dep_2.name]
}
