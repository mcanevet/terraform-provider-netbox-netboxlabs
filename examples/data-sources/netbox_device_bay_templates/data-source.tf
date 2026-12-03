data "netbox_device_bay_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
