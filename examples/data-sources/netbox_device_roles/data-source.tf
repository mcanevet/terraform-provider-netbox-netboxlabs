data "netbox_device_roles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
