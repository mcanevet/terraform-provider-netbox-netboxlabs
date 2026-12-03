data "netbox_front_ports" "example" {
  filters = {
    name__ic = ["example"]
  }
}
