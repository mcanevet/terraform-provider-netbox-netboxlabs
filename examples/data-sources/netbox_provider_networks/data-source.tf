data "netbox_provider_networks" "example" {
  filters = {
    name__ic = ["example"]
  }
}
