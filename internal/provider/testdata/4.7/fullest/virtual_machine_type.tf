resource "netbox_platform" "dep_1" {
  name = "zzconformance14701"
  slug = "zzconformance14702"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance14709"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance14707"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance14712"
  slug = "zzconformance14713"
}

resource "netbox_virtual_machine_type" "subject" {
  comments            = "zzconformance14710"
  default_memory      = 14704
  default_platform_id = netbox_platform.dep_1.id
  default_vcpus       = 1.0
  description         = "zzconformance14705"
  name                = "zzconformance14698"
  owner_id            = netbox_owner.dep_3.id
  slug                = "zzconformance14699"
  tags                = [netbox_tag.dep_4.name]
}
