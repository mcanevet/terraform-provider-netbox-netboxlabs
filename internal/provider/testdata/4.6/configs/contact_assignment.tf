resource "netbox_contact" "dep_1" {
  name = "zzconformance2024"
}

resource "netbox_contact_role" "dep_2" {
  name = "zzconformance2026"
  slug = "zzconformance2027"
}

resource "netbox_site" "dep_3" {
  name = "zzconformance2028"
  slug = "zzconformance2029"
}

resource "netbox_contact_assignment" "subject" {
  contact_id  = netbox_contact.dep_1.id
  object_id   = netbox_site.dep_3.id
  object_type = "dcim.site"
  role_id     = netbox_contact_role.dep_2.id
}
