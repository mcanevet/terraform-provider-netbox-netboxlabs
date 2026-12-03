data "netbox_console_server_ports" "example" {
  filters = {
    name__ic = ["example"]
  }
}
