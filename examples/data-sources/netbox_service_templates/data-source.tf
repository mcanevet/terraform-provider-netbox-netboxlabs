data "netbox_service_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
