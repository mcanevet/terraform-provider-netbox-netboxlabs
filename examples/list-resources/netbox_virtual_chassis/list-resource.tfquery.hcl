list "netbox_virtual_chassis" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      q = ["example"]
    }
  }
}
