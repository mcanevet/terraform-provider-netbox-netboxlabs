data "netbox_event_rules" "example" {
  filters = {
    name__ic = ["example"]
  }
}
