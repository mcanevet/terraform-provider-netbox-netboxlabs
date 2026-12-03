data "netbox_ipsec_profiles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
