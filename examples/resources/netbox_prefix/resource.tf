resource "netbox_prefix" "example" {
  prefix = "10.44.7.0/24"
}

# Or have NetBox choose prefix:
resource "netbox_prefix" "allocated" {
  allocate_from = {
    prefix        = netbox_prefix.example.id
    prefix_length = 28
  }
}
