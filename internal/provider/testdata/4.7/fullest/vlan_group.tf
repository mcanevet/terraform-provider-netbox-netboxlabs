resource "netbox_tenant" "dep_1" {
  name = "zzconformance13391"
  slug = "zzconformance13392"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance13397"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance13395"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance13400"
  slug = "zzconformance13401"
}

resource "netbox_cluster_type" "dep_5" {
  name = "zzconformance13404"
  slug = "zzconformance13405"
}

resource "netbox_cluster" "dep_6" {
  name    = "zzconformance13402"
  type_id = netbox_cluster_type.dep_5.id
}

resource "netbox_vlan_group" "subject" {
  comments    = "zzconformance13398"
  description = "zzconformance13393"
  name        = "zzconformance13386"
  owner_id    = netbox_owner.dep_3.id
  scope_id    = netbox_cluster.dep_6.id
  scope_type  = "virtualization.cluster"
  slug        = "zzconformance13387"
  tags        = [netbox_tag.dep_4.name]
  tenant_id   = netbox_tenant.dep_1.id
}
