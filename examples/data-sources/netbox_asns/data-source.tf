data "netbox_asns" "example" {
  filters = {
    q = ["example"]
  }
}
