data "netbox_sites" "example" {
  filters = {
    name__ic = ["example"]
  }
}
