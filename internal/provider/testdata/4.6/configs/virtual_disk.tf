resource "netbox_site" "dep_1" {
  name = "zzconformance12325"
  slug = "zzconformance12326"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "zzconformance12323"
  site_id = netbox_site.dep_1.id
}

resource "netbox_virtual_disk" "subject" {
  name               = "zzconformance12327"
  size               = 12328
  virtual_machine_id = netbox_virtual_machine.dep_2.id
}
