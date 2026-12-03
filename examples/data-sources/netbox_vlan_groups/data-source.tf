data "netbox_vlan_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
