data "netbox_users" "example" {
  filters = {
    username__ic = ["example"]
  }
}
