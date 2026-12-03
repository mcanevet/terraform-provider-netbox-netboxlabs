data "netbox_power_port_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
