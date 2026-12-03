data "netbox_rack_roles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
