list "netbox_virtual_circuit" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      cid__ic = ["example"]
    }
  }
}
