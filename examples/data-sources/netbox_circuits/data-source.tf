data "netbox_circuits" "example" {
  filters = {
    cid__ic = ["example"]
  }
}
