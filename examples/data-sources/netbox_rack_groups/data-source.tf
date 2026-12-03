data "netbox_rack_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
