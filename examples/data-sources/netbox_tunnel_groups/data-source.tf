data "netbox_tunnel_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
