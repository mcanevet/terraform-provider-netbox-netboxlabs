data "netbox_rirs" "example" {
  filters = {
    name__ic = ["example"]
  }
}
