data "netbox_cooling_feeds" "example" {
  filters = {
    name__ic = ["example"]
  }
}
