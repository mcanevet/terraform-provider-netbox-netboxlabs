resource "netbox_contact_group" "dep_1" {
  name = "zzconformance2079"
  slug = "zzconformance2080"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance2083"
  slug = "zzconformance2084"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance2088"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance2086"
}

resource "netbox_contact_group" "subject" {
  comments    = "zzconformance2089"
  description = "zzconformance2081"
  name        = "zzconformance2076"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_contact_group.dep_1.id
  slug        = "zzconformance2077"
  tags        = [netbox_tag.dep_2.name]
}
