list "netbox_custom_link" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      name__ic = ["example"]
    }
  }
}
