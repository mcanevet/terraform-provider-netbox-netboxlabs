data "netbox_virtual_machines" "example" {
  filters = {
    name__ic = ["example"]
  }
}
