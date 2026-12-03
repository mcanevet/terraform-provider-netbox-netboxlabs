data "netbox_virtual_device_contexts" "example" {
  filters = {
    q = ["example"]
  }
}
