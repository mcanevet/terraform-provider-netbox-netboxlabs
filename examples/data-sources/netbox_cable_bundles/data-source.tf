data "netbox_cable_bundles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
