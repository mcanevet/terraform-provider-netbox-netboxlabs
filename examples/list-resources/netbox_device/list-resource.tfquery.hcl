list "netbox_device" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      name__ic = ["example"]
    }
  }
}
