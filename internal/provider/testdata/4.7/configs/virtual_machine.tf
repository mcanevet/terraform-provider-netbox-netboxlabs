resource "netbox_site" "dep_1" {
  name = "zzconformance14619"
  slug = "zzconformance14620"
}

resource "netbox_virtual_machine" "subject" {
  name    = "zzconformance14617"
  site_id = netbox_site.dep_1.id
}
