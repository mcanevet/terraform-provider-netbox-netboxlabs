data "netbox_contact_roles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
