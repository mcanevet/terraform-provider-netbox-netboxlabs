list "netbox_fhrp_group_assignment" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      interface_type__ic = ["example"]
    }
  }
}
