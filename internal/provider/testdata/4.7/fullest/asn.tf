resource "netbox_rir" "dep_1" {
  name = "zzconformance0050"
  slug = "zzconformance0051"
}

resource "netbox_role" "dep_2" {
  name = "zzconformance0053"
  slug = "zzconformance0054"
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance0056"
  slug = "zzconformance0057"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance0062"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance0060"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance0065"
  slug = "zzconformance0066"
}

resource "netbox_asn" "subject" {
  asn         = 48
  comments    = "zzconformance0063"
  description = "zzconformance0058"
  owner_id    = netbox_owner.dep_5.id
  rir_id      = netbox_rir.dep_1.id
  role_id     = netbox_role.dep_2.id
  tags        = [netbox_tag.dep_6.name]
  tenant_id   = netbox_tenant.dep_3.id
}
