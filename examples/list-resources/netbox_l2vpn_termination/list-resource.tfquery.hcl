list "netbox_l2vpn_termination" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      assigned_object_type__ic = ["example"]
    }
  }
}
