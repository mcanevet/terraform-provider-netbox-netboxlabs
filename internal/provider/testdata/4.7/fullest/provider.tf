resource "netbox_owner_group" "dep_1" {
  name = "zzconformance11346"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance11344"
}

resource "netbox_rir" "dep_3" {
  name = "zzconformance11351"
  slug = "zzconformance11352"
}

resource "netbox_asn" "dep_4" {
  asn    = 11349
  rir_id = netbox_rir.dep_3.id
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance11354"
  slug = "zzconformance11355"
}

resource "netbox_provider" "subject" {
  asn_ids     = [netbox_asn.dep_4.id]
  comments    = "zzconformance11347"
  description = "zzconformance11342"
  name        = "zzconformance11340"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance11341"
  tags        = [netbox_tag.dep_5.name]
}
