data "netbox_cooling_outflows" "example" {
  filters = {
    name__ic = ["example"]
  }
}
