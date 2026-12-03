data "netbox_fhrp_group_assignments" "example" {
  filters = {
    interface_type__ic = ["example"]
  }
}
