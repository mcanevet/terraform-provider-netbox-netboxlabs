resource "netbox_virtual_machine_primary_ip4" "example" {
  virtual_machine_id = netbox_virtual_machine.example.id
  primary_ip4_id     = netbox_ip_address.example.id
}
