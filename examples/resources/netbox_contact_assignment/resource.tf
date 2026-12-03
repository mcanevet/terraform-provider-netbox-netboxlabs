resource "netbox_contact" "dep_1" {
  name = "example-2041"
}

resource "netbox_contact_role" "dep_2" {
  name = "example-2043"
  slug = "example-2044"
}

resource "netbox_site" "dep_3" {
  name = "example-2045"
  slug = "example-2046"
}

resource "netbox_contact_assignment" "example" {
  contact_id  = netbox_contact.dep_1.id
  object_id   = netbox_site.dep_3.id
  object_type = "dcim.site"
  role_id     = netbox_contact_role.dep_2.id
}
