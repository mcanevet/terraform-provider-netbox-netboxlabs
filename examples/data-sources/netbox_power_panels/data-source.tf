data "netbox_power_panels" "example" {
  filters = {
    name__ic = ["example"]
  }
}
