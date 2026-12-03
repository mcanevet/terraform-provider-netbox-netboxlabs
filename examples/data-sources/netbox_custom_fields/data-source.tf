data "netbox_custom_fields" "example" {
  filters = {
    name__ic = ["example"]
  }
}
