data "netbox_power_outlets" "example" {
  filters = {
    name__ic = ["example"]
  }
}
