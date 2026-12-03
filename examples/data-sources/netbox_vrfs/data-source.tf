data "netbox_vrfs" "example" {
  filters = {
    q = ["example"]
  }
}
