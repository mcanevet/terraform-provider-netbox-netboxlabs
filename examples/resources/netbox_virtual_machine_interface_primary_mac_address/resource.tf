resource "netbox_virtual_machine_interface_primary_mac_address" "example" {
  virtual_machine_interface_id = netbox_virtual_machine_interface.example.id
  primary_mac_address_id       = netbox_mac_address.example.id
}
