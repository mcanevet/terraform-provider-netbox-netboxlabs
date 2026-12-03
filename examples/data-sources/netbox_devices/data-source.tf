data "netbox_devices" "example" {
  filters = {
    name__ic = ["example"]
  }
}
