list "netbox_module_type" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      model__ic = ["example"]
    }
  }
}
