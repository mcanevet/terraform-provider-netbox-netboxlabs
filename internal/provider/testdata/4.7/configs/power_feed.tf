resource "netbox_site" "dep_1" {
  name = "zzconformance10370"
  slug = "zzconformance10371"
}

resource "netbox_power_panel" "dep_2" {
  name    = "zzconformance10372"
  site_id = netbox_site.dep_1.id
}

resource "netbox_power_feed" "subject" {
  name           = "zzconformance10373"
  power_panel_id = netbox_power_panel.dep_2.id
}
