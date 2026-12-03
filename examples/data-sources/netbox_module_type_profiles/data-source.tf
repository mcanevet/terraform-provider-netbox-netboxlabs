data "netbox_module_type_profiles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
