resource "netbox_site" "dep_1" {
  name = "zzconformance7307"
  slug = "zzconformance7308"
}

resource "netbox_location" "subject" {
  name    = "zzconformance7304"
  site_id = netbox_site.dep_1.id
  slug    = "zzconformance7305"
}
