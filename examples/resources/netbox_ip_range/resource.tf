resource "netbox_ip_range" "example" {
  end_address   = "10.20.93.1/24"
  start_address = "10.20.92.1/24"
}
