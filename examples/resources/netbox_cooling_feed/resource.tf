resource "netbox_site" "dep_1" {
  name = "example-2282"
  slug = "example-2283"
}

resource "netbox_cooling_source" "dep_2" {
  name    = "example-2284"
  site_id = netbox_site.dep_1.id
  type    = "chiller"
}

resource "netbox_cooling_feed" "example" {
  cooling_source_id = netbox_cooling_source.dep_2.id
  name              = "example-2286"
}
