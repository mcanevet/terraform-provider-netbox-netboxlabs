data "netbox_vlan_translation_rules" "example" {
  filters = {
    q = ["example"]
  }
}
