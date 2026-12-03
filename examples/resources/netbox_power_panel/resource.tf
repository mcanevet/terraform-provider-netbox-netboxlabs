resource "netbox_site" "dep_1" {
  name = "example-10816"
  slug = "example-10817"
}

resource "netbox_power_panel" "example" {
  name    = "example-10818"
  site_id = netbox_site.dep_1.id
}
