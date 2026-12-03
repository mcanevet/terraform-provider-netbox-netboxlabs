resource "netbox_platform" "dep_1" {
  name = "zzconformance12756"
  slug = "zzconformance12757"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance12764"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance12762"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance12767"
  slug = "zzconformance12768"
}

resource "netbox_virtual_machine_type" "subject" {
  comments            = "zzconformance12765"
  default_memory      = 12759
  default_platform_id = netbox_platform.dep_1.id
  default_vcpus       = 1.0
  description         = "zzconformance12760"
  name                = "zzconformance12753"
  owner_id            = netbox_owner.dep_3.id
  slug                = "zzconformance12754"
  tags                = [netbox_tag.dep_4.name]
}
