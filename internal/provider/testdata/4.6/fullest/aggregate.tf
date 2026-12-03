resource "netbox_rir" "dep_1" {
  name = "zzconformance0184"
  slug = "zzconformance0185"
}

resource "netbox_tenant" "dep_2" {
  name = "zzconformance0187"
  slug = "zzconformance0188"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance0194"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance0192"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance0197"
  slug = "zzconformance0198"
}

resource "netbox_aggregate" "subject" {
  comments    = "zzconformance0195"
  date_added  = "2020-01-01"
  description = "zzconformance0190"
  owner_id    = netbox_owner.dep_4.id
  prefix      = "10.0.182.0/24"
  rir_id      = netbox_rir.dep_1.id
  tags        = [netbox_tag.dep_5.name]
  tenant_id   = netbox_tenant.dep_2.id
}
