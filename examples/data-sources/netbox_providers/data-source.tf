data "netbox_providers" "example" {
  filters = {
    name__ic = ["example"]
  }
}
