resource "netbox_site" "dep_1" {
  name = "example-3097"
  slug = "example-3098"
}

resource "netbox_cooling_source" "example" {
  name    = "example-3099"
  site_id = netbox_site.dep_1.id
  type    = "chiller"
}
