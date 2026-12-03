data "netbox_services" "example" {
  filters = {
    q = ["example"]
  }
}
