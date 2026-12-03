data "netbox_webhooks" "example" {
  filters = {
    name__ic = ["example"]
  }
}
