data "netbox_custom_field_choice_sets" "example" {
  filters = {
    name__ic = ["example"]
  }
}
