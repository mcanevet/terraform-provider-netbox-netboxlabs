data "netbox_l2vpns" "example" {
  filters = {
    name__ic = ["example"]
  }
}
