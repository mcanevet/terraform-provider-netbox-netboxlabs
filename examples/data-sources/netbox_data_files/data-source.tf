data "netbox_data_files" "example" {
  filters = {
    path__ic = ["example"]
  }
}
