data "netbox_export_templates" "example" {
  filters = {
    q = ["example"]
  }
}
