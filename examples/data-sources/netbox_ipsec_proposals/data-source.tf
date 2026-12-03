data "netbox_ipsec_proposals" "example" {
  filters = {
    name__ic = ["example"]
  }
}
