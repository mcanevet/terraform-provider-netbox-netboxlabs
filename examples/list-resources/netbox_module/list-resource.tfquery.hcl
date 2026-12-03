list "netbox_module" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      q = ["example"]
    }
  }
}
