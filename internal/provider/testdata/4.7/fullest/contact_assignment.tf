resource "netbox_contact" "dep_1" {
  name = "zzconformance2050"
}

resource "netbox_contact_role" "dep_2" {
  name = "zzconformance2052"
  slug = "zzconformance2053"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance2056"
  slug = "zzconformance2057"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance2058"
  slug = "zzconformance2059"
}

resource "netbox_contact_assignment" "subject" {
  contact_id  = netbox_contact.dep_1.id
  object_id   = netbox_site.dep_4.id
  object_type = "dcim.site"
  priority    = "primary"
  role_id     = netbox_contact_role.dep_2.id
  tags        = [netbox_tag.dep_3.name]
}
