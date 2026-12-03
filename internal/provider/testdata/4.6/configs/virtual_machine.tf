resource "netbox_site" "dep_1" {
  name = "zzconformance12674"
  slug = "zzconformance12675"
}

resource "netbox_virtual_machine" "subject" {
  name    = "zzconformance12672"
  site_id = netbox_site.dep_1.id
}
