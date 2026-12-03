data "netbox_site_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
