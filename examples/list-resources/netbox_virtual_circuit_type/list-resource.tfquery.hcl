list "netbox_virtual_circuit_type" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      name__ic = ["example"]
    }
  }
}
