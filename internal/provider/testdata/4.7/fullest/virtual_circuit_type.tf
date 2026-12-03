resource "netbox_owner_group" "dep_1" {
  name = "zzconformance14126"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance14124"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance14129"
  slug = "zzconformance14130"
}

resource "netbox_virtual_circuit_type" "subject" {
  color       = "003729"
  comments    = "zzconformance14127"
  description = "zzconformance14122"
  name        = "zzconformance14119"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance14120"
  tags        = [netbox_tag.dep_3.name]
}
