data "netbox_module_bay_types" "example" {
  filters = {
    name__ic = ["example"]
  }
}
