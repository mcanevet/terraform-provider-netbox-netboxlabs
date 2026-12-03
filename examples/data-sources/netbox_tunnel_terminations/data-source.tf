data "netbox_tunnel_terminations" "example" {
  filters = {
    termination_type__ic = ["example"]
  }
}
