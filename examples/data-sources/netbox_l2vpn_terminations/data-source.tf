data "netbox_l2vpn_terminations" "example" {
  filters = {
    assigned_object_type__ic = ["example"]
  }
}
