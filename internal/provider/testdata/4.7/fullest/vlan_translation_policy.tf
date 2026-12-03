resource "netbox_owner_group" "dep_1" {
  name = "zzconformance13434"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance13432"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance13437"
  slug = "zzconformance13438"
}

resource "netbox_vlan_translation_policy" "subject" {
  comments    = "zzconformance13435"
  description = "zzconformance13430"
  name        = "zzconformance13429"
  owner_id    = netbox_owner.dep_2.id
  tags        = [netbox_tag.dep_3.name]
}
