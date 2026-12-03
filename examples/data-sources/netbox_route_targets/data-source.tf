data "netbox_route_targets" "example" {
  filters = {
    name__ic = ["example"]
  }
}
