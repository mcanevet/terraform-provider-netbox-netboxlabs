data "netbox_regions" "example" {
  filters = {
    name__ic = ["example"]
  }
}
