data "netbox_vlan_translation_policies" "example" {
  filters = {
    name__ic = ["example"]
  }
}
