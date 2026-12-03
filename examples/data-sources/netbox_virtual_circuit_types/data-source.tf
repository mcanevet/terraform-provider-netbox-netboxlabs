data "netbox_virtual_circuit_types" "example" {
  filters = {
    name__ic = ["example"]
  }
}
