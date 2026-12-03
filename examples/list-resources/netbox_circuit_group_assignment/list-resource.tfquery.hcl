list "netbox_circuit_group_assignment" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      member_type__ic = ["example"]
    }
  }
}
