data "netbox_console_port_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
