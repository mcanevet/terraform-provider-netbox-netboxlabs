resource "netbox_vlan" "example" {
  name = "example-13314"
  vid  = 1
}

# Or have NetBox choose vid:
resource "netbox_vlan" "allocated" {
  allocate_from = {
    vlan_group = netbox_vlan_group.example.id
  }
  name = "example"
}
