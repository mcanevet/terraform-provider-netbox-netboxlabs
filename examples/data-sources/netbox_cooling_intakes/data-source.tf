data "netbox_cooling_intakes" "example" {
  filters = {
    name__ic = ["example"]
  }
}
