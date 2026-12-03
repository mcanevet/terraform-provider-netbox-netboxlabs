list "netbox_user" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      username__ic = ["example"]
    }
  }
}
