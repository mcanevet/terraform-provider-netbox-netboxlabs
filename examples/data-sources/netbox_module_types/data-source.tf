data "netbox_module_types" "example" {
  filters = {
    model__ic = ["example"]
  }
}
