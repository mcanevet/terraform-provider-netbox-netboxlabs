resource "netbox_site" "dep_1" {
  name = "zzconformance3097"
  slug = "zzconformance3098"
}

resource "netbox_cooling_source" "subject" {
  name    = "zzconformance3099"
  site_id = netbox_site.dep_1.id
  type    = "chiller"
}
