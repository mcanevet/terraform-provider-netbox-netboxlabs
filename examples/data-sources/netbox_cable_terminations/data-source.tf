data "netbox_cable_terminations" "example" {
  filters = {
    termination_type__ic = ["example"]
  }
}
