resource "netbox_cluster_type" "dep_1" {
  name = "zzconformance0895"
  slug = "zzconformance0896"
}

resource "netbox_cluster_group" "dep_2" {
  name = "zzconformance0898"
  slug = "zzconformance0899"
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance0902"
  slug = "zzconformance0903"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance0910"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance0908"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance0913"
  slug = "zzconformance0914"
}

resource "netbox_site" "dep_7" {
  name = "zzconformance0918"
  slug = "zzconformance0919"
}

resource "netbox_location" "dep_8" {
  name    = "zzconformance0915"
  site_id = netbox_site.dep_7.id
  slug    = "zzconformance0916"
}

resource "netbox_cluster" "subject" {
  comments    = "zzconformance0911"
  description = "zzconformance0906"
  group_id    = netbox_cluster_group.dep_2.id
  name        = "zzconformance0893"
  owner_id    = netbox_owner.dep_5.id
  scope_id    = netbox_location.dep_8.id
  scope_type  = "dcim.location"
  status      = "planned"
  tags        = [netbox_tag.dep_6.name]
  tenant_id   = netbox_tenant.dep_3.id
  type_id     = netbox_cluster_type.dep_1.id
}
