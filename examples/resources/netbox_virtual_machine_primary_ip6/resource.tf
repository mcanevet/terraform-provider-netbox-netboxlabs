resource "netbox_virtual_machine_primary_ip6" "example" {
  virtual_machine_id = netbox_virtual_machine.example.id
  primary_ip6_id     = netbox_ip_address.example.id
}
