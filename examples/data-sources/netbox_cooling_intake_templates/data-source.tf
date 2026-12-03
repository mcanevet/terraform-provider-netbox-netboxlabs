data "netbox_cooling_intake_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
