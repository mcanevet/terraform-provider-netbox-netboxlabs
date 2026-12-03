list "netbox_tunnel_termination" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      termination_type__ic = ["example"]
    }
  }
}
