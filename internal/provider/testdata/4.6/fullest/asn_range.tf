resource "netbox_rir" "dep_1" {
  name = "zzconformance0123"
  slug = "zzconformance0124"
}

resource "netbox_tenant" "dep_2" {
  name = "zzconformance0128"
  slug = "zzconformance0129"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance0134"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance0132"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance0137"
  slug = "zzconformance0138"
}

resource "netbox_asn_range" "subject" {
  comments    = "zzconformance0135"
  description = "zzconformance0130"
  end         = 126
  name        = "zzconformance0120"
  owner_id    = netbox_owner.dep_4.id
  rir_id      = netbox_rir.dep_1.id
  slug        = "zzconformance0121"
  start       = 125
  tags        = [netbox_tag.dep_5.name]
  tenant_id   = netbox_tenant.dep_2.id
}
