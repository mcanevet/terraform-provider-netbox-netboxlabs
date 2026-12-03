resource "netbox_virtual_device_context_primary_ip4" "example" {
  virtual_device_context_id = netbox_virtual_device_context.example.id
  primary_ip4_id            = netbox_ip_address.example.id
}
