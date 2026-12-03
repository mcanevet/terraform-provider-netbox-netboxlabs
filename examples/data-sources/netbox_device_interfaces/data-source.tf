data "netbox_device_interfaces" "example" {
  filters = {
    name__ic = ["example"]
  }
}
