data "netbox_console_ports" "example" {
  filters = {
    name__ic = ["example"]
  }
}
