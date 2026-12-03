data "netbox_owners" "example" {
  filters = {
    name__ic = ["example"]
  }
}
