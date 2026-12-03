data "netbox_circuit_group_assignments" "example" {
  filters = {
    member_type__ic = ["example"]
  }
}
