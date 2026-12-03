data "netbox_mac_addresses" "example" {
  filters = {
    q = ["example"]
  }
}
