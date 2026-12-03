list "netbox_subscription" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      object_type__ic = ["example"]
    }
  }
}
