data "netbox_virtual_machine_interfaces" "example" {
  filters = {
    name__ic = ["example"]
  }
}
