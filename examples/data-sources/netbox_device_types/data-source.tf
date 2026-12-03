data "netbox_device_types" "example" {
  filters = {
    model__ic = ["example"]
  }
}
