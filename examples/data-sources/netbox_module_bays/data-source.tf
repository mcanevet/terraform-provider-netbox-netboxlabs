data "netbox_module_bays" "example" {
  filters = {
    name__ic = ["example"]
  }
}
