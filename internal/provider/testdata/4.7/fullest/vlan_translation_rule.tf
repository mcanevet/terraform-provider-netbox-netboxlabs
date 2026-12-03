resource "netbox_vlan_translation_policy" "dep_1" {
  name = "zzconformance13465"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance13470"
  slug = "zzconformance13471"
}

resource "netbox_vlan_translation_rule" "subject" {
  description = "zzconformance13468"
  local_vid   = 1
  policy_id   = netbox_vlan_translation_policy.dep_1.id
  remote_vid  = 1
  tags        = [netbox_tag.dep_2.name]
}
