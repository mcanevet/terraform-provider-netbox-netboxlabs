data "netbox_roles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
