data "netbox_config_templates" "example" {
  filters = {
    q = ["example"]
  }
}
