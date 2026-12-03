data "netbox_interface_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
