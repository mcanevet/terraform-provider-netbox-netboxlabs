resource "netbox_contact" "dep_1" {
  name = "zzconformance2033"
}

resource "netbox_contact_role" "dep_2" {
  name = "zzconformance2035"
  slug = "zzconformance2036"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance2039"
  slug = "zzconformance2040"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance2041"
  slug = "zzconformance2042"
}

resource "netbox_contact_assignment" "subject" {
  contact_id  = netbox_contact.dep_1.id
  object_id   = netbox_site.dep_4.id
  object_type = "dcim.site"
  priority    = "primary"
  role_id     = netbox_contact_role.dep_2.id
  tags        = [netbox_tag.dep_3.name]
}
