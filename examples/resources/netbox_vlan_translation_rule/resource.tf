resource "netbox_vlan_translation_policy" "dep_1" {
  name = "example-13461"
}

resource "netbox_vlan_translation_rule" "example" {
  local_vid  = 1
  policy_id  = netbox_vlan_translation_policy.dep_1.id
  remote_vid = 1
}
