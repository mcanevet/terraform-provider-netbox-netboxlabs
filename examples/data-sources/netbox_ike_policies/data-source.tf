data "netbox_ike_policies" "example" {
  filters = {
    name__ic = ["example"]
  }
}
