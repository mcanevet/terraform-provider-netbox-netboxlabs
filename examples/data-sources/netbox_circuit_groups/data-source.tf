data "netbox_circuit_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
