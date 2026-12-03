data "netbox_custom_links" "example" {
  filters = {
    name__ic = ["example"]
  }
}
