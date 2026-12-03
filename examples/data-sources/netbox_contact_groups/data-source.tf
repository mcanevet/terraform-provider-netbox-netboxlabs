data "netbox_contact_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
