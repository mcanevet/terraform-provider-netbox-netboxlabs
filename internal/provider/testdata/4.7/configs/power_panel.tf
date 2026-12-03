resource "netbox_site" "dep_1" {
  name = "zzconformance10816"
  slug = "zzconformance10817"
}

resource "netbox_power_panel" "subject" {
  name    = "zzconformance10818"
  site_id = netbox_site.dep_1.id
}
