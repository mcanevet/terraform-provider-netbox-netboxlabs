data "netbox_rear_ports" "example" {
  filters = {
    name__ic = ["example"]
  }
}
