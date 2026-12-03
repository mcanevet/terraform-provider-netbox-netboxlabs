data "netbox_tunnels" "example" {
  filters = {
    name__ic = ["example"]
  }
}
