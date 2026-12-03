resource "netbox_owner_group" "dep_1" {
  name = "zzconformance9344"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance9342"
}

resource "netbox_rir" "dep_3" {
  name = "zzconformance9349"
  slug = "zzconformance9350"
}

resource "netbox_asn" "dep_4" {
  asn    = 9347
  rir_id = netbox_rir.dep_3.id
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance9352"
  slug = "zzconformance9353"
}

resource "netbox_provider" "subject" {
  asn_ids     = [netbox_asn.dep_4.id]
  comments    = "zzconformance9345"
  description = "zzconformance9340"
  name        = "zzconformance9338"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance9339"
  tags        = [netbox_tag.dep_5.name]
}
