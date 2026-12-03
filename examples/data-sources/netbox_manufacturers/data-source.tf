data "netbox_manufacturers" "example" {
  filters = {
    name__ic = ["example"]
  }
}
