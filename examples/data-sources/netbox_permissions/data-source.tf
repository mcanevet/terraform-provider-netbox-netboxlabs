data "netbox_permissions" "example" {
  filters = {
    q = ["example"]
  }
}
