data "netbox_owner_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
