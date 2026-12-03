data "netbox_contact_assignments" "example" {
  filters = {
    object_type__ic = ["example"]
  }
}
