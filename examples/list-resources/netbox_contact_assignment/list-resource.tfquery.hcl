list "netbox_contact_assignment" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      object_type__ic = ["example"]
    }
  }
}
