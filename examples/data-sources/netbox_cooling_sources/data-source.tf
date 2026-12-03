data "netbox_cooling_sources" "example" {
  filters = {
    name__ic = ["example"]
  }
}
