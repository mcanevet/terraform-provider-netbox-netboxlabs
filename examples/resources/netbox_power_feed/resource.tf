resource "netbox_site" "dep_1" {
  name = "example-10370"
  slug = "example-10371"
}

resource "netbox_power_panel" "dep_2" {
  name    = "example-10372"
  site_id = netbox_site.dep_1.id
}

resource "netbox_power_feed" "example" {
  name           = "example-10373"
  power_panel_id = netbox_power_panel.dep_2.id
}
