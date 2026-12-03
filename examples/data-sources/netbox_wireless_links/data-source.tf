data "netbox_wireless_links" "example" {
  filters = {
    q = ["example"]
  }
}
