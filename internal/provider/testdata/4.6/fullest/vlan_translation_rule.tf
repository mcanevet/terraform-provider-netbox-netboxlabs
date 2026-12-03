resource "netbox_vlan_translation_policy" "dep_1" {
  name = "zzconformance11440"
}

resource "netbox_vlan_translation_rule" "subject" {
  description = "zzconformance11443"
  local_vid   = 1
  policy_id   = netbox_vlan_translation_policy.dep_1.id
  remote_vid  = 1
}
