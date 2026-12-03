data "netbox_asn_ranges" "example" {
  filters = {
    name__ic = ["example"]
  }
}
