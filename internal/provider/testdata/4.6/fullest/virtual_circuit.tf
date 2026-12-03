resource "netbox_provider" "dep_1" {
  name = "zzconformance11897"
  slug = "zzconformance11898"
}

resource "netbox_provider_network" "dep_2" {
  name        = "zzconformance11899"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "zzconformance11901"
  slug = "zzconformance11902"
}

resource "netbox_tenant" "dep_4" {
  name = "zzconformance11905"
  slug = "zzconformance11906"
}

resource "netbox_owner_group" "dep_5" {
  name = "zzconformance11911"
}

resource "netbox_owner" "dep_6" {
  group_id = netbox_owner_group.dep_5.id
  name     = "zzconformance11909"
}

resource "netbox_tag" "dep_7" {
  name = "zzconformance11914"
  slug = "zzconformance11915"
}

resource "netbox_virtual_circuit" "subject" {
  cid                 = "zzconformance11894"
  comments            = "zzconformance11912"
  description         = "zzconformance11907"
  owner_id            = netbox_owner.dep_6.id
  provider_network_id = netbox_provider_network.dep_2.id
  status              = "planned"
  tags                = [netbox_tag.dep_7.name]
  tenant_id           = netbox_tenant.dep_4.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}
