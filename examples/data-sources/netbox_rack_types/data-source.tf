data "netbox_rack_types" "example" {
  filters = {
    slug__ic = ["example"]
  }
}
