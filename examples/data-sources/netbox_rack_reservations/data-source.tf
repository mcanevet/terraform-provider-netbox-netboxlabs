data "netbox_rack_reservations" "example" {
  filters = {
    q = ["example"]
  }
}
