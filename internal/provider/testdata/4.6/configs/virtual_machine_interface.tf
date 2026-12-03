resource "netbox_site" "dep_1" {
  name = "zzconformance11625"
  slug = "zzconformance11626"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "zzconformance11623"
  site_id = netbox_site.dep_1.id
}

resource "netbox_virtual_machine_interface" "subject" {
  name               = "zzconformance11627"
  virtual_machine_id = netbox_virtual_machine.dep_2.id
}
