resource "netbox_site" "dep_1" {
  name = "example-9225"
  slug = "example-9226"
}

resource "netbox_location" "example" {
  name    = "example-9222"
  site_id = netbox_site.dep_1.id
  slug    = "example-9223"
}
