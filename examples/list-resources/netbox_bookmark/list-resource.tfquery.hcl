list "netbox_bookmark" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      object_type__ic = ["example"]
    }
  }
}
