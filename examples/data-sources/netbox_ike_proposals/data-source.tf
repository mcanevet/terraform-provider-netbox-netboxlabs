data "netbox_ike_proposals" "example" {
  filters = {
    name__ic = ["example"]
  }
}
