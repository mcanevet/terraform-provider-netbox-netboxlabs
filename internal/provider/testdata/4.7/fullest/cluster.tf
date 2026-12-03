resource "netbox_cluster_type" "dep_1" {
  name = "zzconformance0912"
  slug = "zzconformance0913"
}

resource "netbox_cluster_group" "dep_2" {
  name = "zzconformance0915"
  slug = "zzconformance0916"
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance0919"
  slug = "zzconformance0920"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance0927"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance0925"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance0930"
  slug = "zzconformance0931"
}

resource "netbox_site" "dep_7" {
  name = "zzconformance0935"
  slug = "zzconformance0936"
}

resource "netbox_location" "dep_8" {
  name    = "zzconformance0932"
  site_id = netbox_site.dep_7.id
  slug    = "zzconformance0933"
}

resource "netbox_cluster" "subject" {
  comments    = "zzconformance0928"
  description = "zzconformance0923"
  group_id    = netbox_cluster_group.dep_2.id
  name        = "zzconformance0910"
  owner_id    = netbox_owner.dep_5.id
  scope_id    = netbox_location.dep_8.id
  scope_type  = "dcim.location"
  status      = "planned"
  tags        = [netbox_tag.dep_6.name]
  tenant_id   = netbox_tenant.dep_3.id
  type_id     = netbox_cluster_type.dep_1.id
}
