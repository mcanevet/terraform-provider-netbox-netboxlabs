resource "netbox_virtual_device_context_primary_ip6" "example" {
  virtual_device_context_id = netbox_virtual_device_context.example.id
  primary_ip6_id            = netbox_ip_address.example.id
}
