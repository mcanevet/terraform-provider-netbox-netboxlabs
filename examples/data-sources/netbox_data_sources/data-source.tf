data "netbox_data_sources" "example" {
  filters = {
    name__ic = ["example"]
  }
}
