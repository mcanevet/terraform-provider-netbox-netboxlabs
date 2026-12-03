resource "netbox_provider" "dep_1" {
  name = "zzconformance0550"
  slug = "zzconformance0551"
}

resource "netbox_provider" "dep_2" {
  name = "zzconformance0554"
  slug = "zzconformance0555"
}

resource "netbox_provider_account" "dep_3" {
  account     = "zzconformance0556"
  provider_id = netbox_provider.dep_2.id
}

resource "netbox_circuit_type" "dep_4" {
  name = "zzconformance0558"
  slug = "zzconformance0559"
}

resource "netbox_tenant" "dep_5" {
  name = "zzconformance0562"
  slug = "zzconformance0563"
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance0573"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance0571"
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance0576"
  slug = "zzconformance0577"
}

resource "netbox_circuit" "subject" {
  cid                 = "zzconformance0548"
  comments            = "zzconformance0574"
  commit_rate         = 566
  description         = "zzconformance0567"
  distance            = 1.0
  distance_unit       = "km"
  install_date        = "2020-01-01"
  owner_id            = netbox_owner.dep_7.id
  provider_account_id = netbox_provider_account.dep_3.id
  provider_id         = netbox_provider.dep_2.id
  status              = "planned"
  tags                = [netbox_tag.dep_8.name]
  tenant_id           = netbox_tenant.dep_5.id
  termination_date    = "2020-01-01"
  type_id             = netbox_circuit_type.dep_4.id
}
