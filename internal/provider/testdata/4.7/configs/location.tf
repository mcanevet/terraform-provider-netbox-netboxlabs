resource "netbox_site" "dep_1" {
  name = "zzconformance9225"
  slug = "zzconformance9226"
}

resource "netbox_location" "subject" {
  name    = "zzconformance9222"
  site_id = netbox_site.dep_1.id
  slug    = "zzconformance9223"
}
