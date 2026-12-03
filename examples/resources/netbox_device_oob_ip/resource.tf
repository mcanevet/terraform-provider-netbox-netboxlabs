resource "netbox_device_oob_ip" "example" {
  device_id = netbox_device.example.id
  oob_ip_id = netbox_ip_address.example.id
}
