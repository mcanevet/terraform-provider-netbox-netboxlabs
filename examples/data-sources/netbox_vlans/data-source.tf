data "netbox_vlans" "example" {
  filters = {
    q = ["example"]
  }
}
