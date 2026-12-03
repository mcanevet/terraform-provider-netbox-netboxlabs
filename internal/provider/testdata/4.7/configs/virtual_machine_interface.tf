resource "netbox_site" "dep_1" {
  name = "zzconformance13653"
  slug = "zzconformance13654"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "zzconformance13651"
  site_id = netbox_site.dep_1.id
}

resource "netbox_virtual_machine_interface" "subject" {
  name               = "zzconformance13655"
  virtual_machine_id = netbox_virtual_machine.dep_2.id
}
