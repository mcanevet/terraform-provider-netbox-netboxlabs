resource "netbox_provider" "dep_1" {
  name = "zzconformance11394"
  slug = "zzconformance11395"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance11402"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance11400"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance11405"
  slug = "zzconformance11406"
}

resource "netbox_provider_account" "subject" {
  account     = "zzconformance11397"
  comments    = "zzconformance11403"
  description = "zzconformance11398"
  name        = "zzconformance11396"
  owner_id    = netbox_owner.dep_3.id
  provider_id = netbox_provider.dep_1.id
  tags        = [netbox_tag.dep_4.name]
}
