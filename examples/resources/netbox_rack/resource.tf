resource "netbox_site" "dep_1" {
  name = "example-11664"
  slug = "example-11665"
}

resource "netbox_rack" "example" {
  name    = "example-11662"
  site_id = netbox_site.dep_1.id
}
