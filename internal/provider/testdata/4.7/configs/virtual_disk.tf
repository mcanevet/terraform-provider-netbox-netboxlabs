resource "netbox_site" "dep_1" {
  name = "zzconformance14353"
  slug = "zzconformance14354"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "zzconformance14351"
  site_id = netbox_site.dep_1.id
}

resource "netbox_virtual_disk" "subject" {
  name               = "zzconformance14355"
  size               = 14356
  virtual_machine_id = netbox_virtual_machine.dep_2.id
}
