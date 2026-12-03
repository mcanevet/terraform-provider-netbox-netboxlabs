list "netbox_provider_account" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      account__ic = ["example"]
    }
  }
}
