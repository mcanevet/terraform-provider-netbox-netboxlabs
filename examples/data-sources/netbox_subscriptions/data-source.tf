data "netbox_subscriptions" "example" {
  filters = {
    object_type__ic = ["example"]
  }
}
