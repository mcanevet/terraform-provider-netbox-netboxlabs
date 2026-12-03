data "netbox_cables" "example" {
  filters = {
    q = ["example"]
  }
}
