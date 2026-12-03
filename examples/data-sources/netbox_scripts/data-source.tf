data "netbox_scripts" "example" {
  filters = {
    name__ic = ["example"]
  }
}
