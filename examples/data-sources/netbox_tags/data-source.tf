data "netbox_tags" "example" {
  filters = {
    name__ic = ["example"]
  }
}
