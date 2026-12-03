data "netbox_ipsec_policies" "example" {
  filters = {
    name__ic = ["example"]
  }
}
