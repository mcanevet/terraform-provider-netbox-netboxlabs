resource "netbox_tenant" "dep_1" {
  name = "zzconformance11395"
  slug = "zzconformance11396"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance11401"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance11399"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance11404"
  slug = "zzconformance11405"
}

resource "netbox_cluster_type" "dep_5" {
  name = "zzconformance11408"
  slug = "zzconformance11409"
}

resource "netbox_cluster" "dep_6" {
  name    = "zzconformance11406"
  type_id = netbox_cluster_type.dep_5.id
}

resource "netbox_vlan_group" "subject" {
  comments    = "zzconformance11402"
  description = "zzconformance11397"
  name        = "zzconformance11390"
  owner_id    = netbox_owner.dep_3.id
  scope_id    = netbox_cluster.dep_6.id
  scope_type  = "virtualization.cluster"
  slug        = "zzconformance11391"
  tags        = [netbox_tag.dep_4.name]
  tenant_id   = netbox_tenant.dep_1.id
}
