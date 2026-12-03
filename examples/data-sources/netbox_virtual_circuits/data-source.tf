data "netbox_virtual_circuits" "example" {
  filters = {
    cid__ic = ["example"]
  }
}
