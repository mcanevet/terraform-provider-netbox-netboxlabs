data "netbox_locations" "example" {
  filters = {
    name__ic = ["example"]
  }
}
