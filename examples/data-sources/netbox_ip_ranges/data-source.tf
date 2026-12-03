data "netbox_ip_ranges" "example" {
  filters = {
    q = ["example"]
  }
}
