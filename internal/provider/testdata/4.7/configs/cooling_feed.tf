resource "netbox_site" "dep_1" {
  name = "zzconformance2282"
  slug = "zzconformance2283"
}

resource "netbox_cooling_source" "dep_2" {
  name    = "zzconformance2284"
  site_id = netbox_site.dep_1.id
  type    = "chiller"
}

resource "netbox_cooling_feed" "subject" {
  cooling_source_id = netbox_cooling_source.dep_2.id
  name              = "zzconformance2286"
}
