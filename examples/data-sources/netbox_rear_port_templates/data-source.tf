data "netbox_rear_port_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
