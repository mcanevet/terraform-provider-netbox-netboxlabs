data "netbox_front_port_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
