data "netbox_power_ports" "example" {
  filters = {
    name__ic = ["example"]
  }
}
