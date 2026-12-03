resource "netbox_site" "dep_1" {
  name = "zzconformance8814"
  slug = "zzconformance8815"
}

resource "netbox_power_panel" "subject" {
  name    = "zzconformance8816"
  site_id = netbox_site.dep_1.id
}
