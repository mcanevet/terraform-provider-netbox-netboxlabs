data "netbox_notification_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
