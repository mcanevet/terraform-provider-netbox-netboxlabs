data "netbox_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
