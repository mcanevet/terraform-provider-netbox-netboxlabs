resource "netbox_site" "dep_1" {
  name = "example-13653"
  slug = "example-13654"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "example-13651"
  site_id = netbox_site.dep_1.id
}

resource "netbox_virtual_machine_interface" "example" {
  name               = "example-13655"
  virtual_machine_id = netbox_virtual_machine.dep_2.id
}
