data "netbox_saved_filters" "example" {
  filters = {
    name__ic = ["example"]
  }
}
