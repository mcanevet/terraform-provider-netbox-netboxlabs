data "netbox_virtual_circuit_terminations" "example" {
  filters = {
    q = ["example"]
  }
}
