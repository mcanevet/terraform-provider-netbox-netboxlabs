data "netbox_virtual_disks" "example" {
  filters = {
    name__ic = ["example"]
  }
}
