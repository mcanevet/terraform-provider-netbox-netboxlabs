data "netbox_platforms" "example" {
  filters = {
    name__ic = ["example"]
  }
}
