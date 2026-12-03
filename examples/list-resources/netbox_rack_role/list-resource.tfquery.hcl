list "netbox_rack_role" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      name__ic = ["example"]
    }
  }
}
