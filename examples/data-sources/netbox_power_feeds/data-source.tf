data "netbox_power_feeds" "example" {
  filters = {
    name__ic = ["example"]
  }
}
