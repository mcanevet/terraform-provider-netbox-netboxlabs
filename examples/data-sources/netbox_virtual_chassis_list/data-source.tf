data "netbox_virtual_chassis_list" "example" {
  filters = {
    q = ["example"]
  }
}
