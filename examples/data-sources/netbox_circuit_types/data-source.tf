data "netbox_circuit_types" "example" {
  filters = {
    name__ic = ["example"]
  }
}
