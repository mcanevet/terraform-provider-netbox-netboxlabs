data "netbox_notifications" "example" {
  filters = {
    object_type__ic = ["example"]
  }
}
