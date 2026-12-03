data "netbox_virtual_machine_types" "example" {
  filters = {
    name__ic = ["example"]
  }
}
