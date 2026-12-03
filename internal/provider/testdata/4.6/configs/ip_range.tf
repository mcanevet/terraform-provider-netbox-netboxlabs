resource "netbox_ip_range" "subject" {
  end_address   = "10.16.107.1/24"
  start_address = "10.16.106.1/24"
}
