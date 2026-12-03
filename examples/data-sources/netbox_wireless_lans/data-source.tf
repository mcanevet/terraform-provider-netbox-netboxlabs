data "netbox_wireless_lans" "example" {
  filters = {
    q = ["example"]
  }
}
