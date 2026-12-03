data "netbox_cooling_outflow_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
