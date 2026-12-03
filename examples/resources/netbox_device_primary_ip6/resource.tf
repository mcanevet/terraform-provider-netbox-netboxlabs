resource "netbox_device_primary_ip6" "example" {
  device_id      = netbox_device.example.id
  primary_ip6_id = netbox_ip_address.example.id
}
