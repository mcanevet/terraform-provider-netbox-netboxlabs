resource "netbox_site" "dep_1" {
  name = "zzconformance9656"
  slug = "zzconformance9657"
}

resource "netbox_rack" "subject" {
  name    = "zzconformance9654"
  site_id = netbox_site.dep_1.id
}
