data "netbox_device_bays" "example" {
  filters = {
    name__ic = ["example"]
  }
}
