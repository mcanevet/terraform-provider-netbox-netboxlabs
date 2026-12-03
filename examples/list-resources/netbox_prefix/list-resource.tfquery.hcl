list "netbox_prefix" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      q = ["example"]
    }
  }
}
