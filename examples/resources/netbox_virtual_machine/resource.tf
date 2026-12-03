resource "netbox_site" "dep_1" {
  name = "example-14619"
  slug = "example-14620"
}

resource "netbox_virtual_machine" "example" {
  name    = "example-14617"
  site_id = netbox_site.dep_1.id
}
