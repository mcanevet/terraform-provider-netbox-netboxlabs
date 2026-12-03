data "netbox_module_bay_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
