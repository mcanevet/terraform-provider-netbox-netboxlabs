data "netbox_racks" "example" {
  filters = {
    name__ic = ["example"]
  }
}
