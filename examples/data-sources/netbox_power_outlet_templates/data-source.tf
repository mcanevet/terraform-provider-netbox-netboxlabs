data "netbox_power_outlet_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
