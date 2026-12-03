data "netbox_config_contexts" "example" {
  filters = {
    name__ic = ["example"]
  }
}
