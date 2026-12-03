resource "netbox_owner_group" "dep_1" {
  name = "zzconformance11424"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance11422"
}

resource "netbox_vlan_translation_policy" "subject" {
  comments    = "zzconformance11425"
  description = "zzconformance11420"
  name        = "zzconformance11419"
  owner_id    = netbox_owner.dep_2.id
}
