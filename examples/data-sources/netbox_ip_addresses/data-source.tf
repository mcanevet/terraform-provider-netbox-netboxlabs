data "netbox_ip_addresses" "example" {
  filters = {
    q = ["example"]
  }
}
