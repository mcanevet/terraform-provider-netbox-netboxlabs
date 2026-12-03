resource "netbox_device_interface_primary_mac_address" "example" {
  device_interface_id    = netbox_device_interface.example.id
  primary_mac_address_id = netbox_mac_address.example.id
}
