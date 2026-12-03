resource "netbox_device_primary_ip4" "example" {
  device_id      = netbox_device.example.id
  primary_ip4_id = netbox_ip_address.example.id
}
