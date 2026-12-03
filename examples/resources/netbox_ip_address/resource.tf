resource "netbox_ip_address" "example" {
  address = "10.20.20.1/24"
}

# Or have NetBox choose address:
resource "netbox_ip_address" "allocated" {
  allocate_from = {
    prefix = netbox_prefix.example.id
  }
}
