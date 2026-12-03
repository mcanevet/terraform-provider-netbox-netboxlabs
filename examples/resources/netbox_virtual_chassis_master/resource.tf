resource "netbox_virtual_chassis_master" "example" {
  virtual_chassis_id = netbox_virtual_chassis.example.id
  master_id          = netbox_device.example.id
}
