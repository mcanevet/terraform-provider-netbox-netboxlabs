data "netbox_tenants" "example" {
  filters = {
    name__ic = ["example"]
  }
}
