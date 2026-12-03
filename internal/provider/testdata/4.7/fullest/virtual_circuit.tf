resource "netbox_provider" "dep_1" {
  name = "zzconformance13925"
  slug = "zzconformance13926"
}

resource "netbox_provider_network" "dep_2" {
  name        = "zzconformance13927"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "zzconformance13929"
  slug = "zzconformance13930"
}

resource "netbox_tenant" "dep_4" {
  name = "zzconformance13933"
  slug = "zzconformance13934"
}

resource "netbox_owner_group" "dep_5" {
  name = "zzconformance13939"
}

resource "netbox_owner" "dep_6" {
  group_id = netbox_owner_group.dep_5.id
  name     = "zzconformance13937"
}

resource "netbox_tag" "dep_7" {
  name = "zzconformance13942"
  slug = "zzconformance13943"
}

resource "netbox_virtual_circuit" "subject" {
  cid                 = "zzconformance13922"
  comments            = "zzconformance13940"
  description         = "zzconformance13935"
  owner_id            = netbox_owner.dep_6.id
  provider_network_id = netbox_provider_network.dep_2.id
  status              = "planned"
  tags                = [netbox_tag.dep_7.name]
  tenant_id           = netbox_tenant.dep_4.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}
