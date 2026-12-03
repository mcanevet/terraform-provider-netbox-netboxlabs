data "netbox_wireless_lan_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
