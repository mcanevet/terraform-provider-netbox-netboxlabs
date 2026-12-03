data "netbox_console_server_port_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
