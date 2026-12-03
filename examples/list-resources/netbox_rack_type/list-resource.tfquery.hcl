list "netbox_rack_type" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      slug__ic = ["example"]
    }
  }
}
