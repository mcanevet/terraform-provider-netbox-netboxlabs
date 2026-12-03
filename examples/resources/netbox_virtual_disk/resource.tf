resource "netbox_site" "dep_1" {
  name = "example-14353"
  slug = "example-14354"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "example-14351"
  site_id = netbox_site.dep_1.id
}

resource "netbox_virtual_disk" "example" {
  name               = "example-14355"
  size               = 14356
  virtual_machine_id = netbox_virtual_machine.dep_2.id
}
