data "netbox_circuit_terminations" "example" {
  filters = {
    q = ["example"]
  }
}
