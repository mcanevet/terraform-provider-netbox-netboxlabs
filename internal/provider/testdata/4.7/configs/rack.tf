resource "netbox_site" "dep_1" {
  name = "zzconformance11664"
  slug = "zzconformance11665"
}

resource "netbox_rack" "subject" {
  name    = "zzconformance11662"
  site_id = netbox_site.dep_1.id
}
