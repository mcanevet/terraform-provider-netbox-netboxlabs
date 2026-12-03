data "netbox_config_context_profiles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
