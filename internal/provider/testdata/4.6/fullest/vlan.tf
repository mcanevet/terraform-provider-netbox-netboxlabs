resource "netbox_site" "dep_1" {
  name = "zzconformance11320"
  slug = "zzconformance11321"
}

resource "netbox_vlan_group" "dep_2" {
  name = "zzconformance11323"
  slug = "zzconformance11324"
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance11328"
  slug = "zzconformance11329"
}

resource "netbox_role" "dep_4" {
  name = "zzconformance11332"
  slug = "zzconformance11333"
}

resource "netbox_owner_group" "dep_5" {
  name = "zzconformance11339"
}

resource "netbox_owner" "dep_6" {
  group_id = netbox_owner_group.dep_5.id
  name     = "zzconformance11337"
}

resource "netbox_tag" "dep_7" {
  name = "zzconformance11342"
  slug = "zzconformance11343"
}

resource "netbox_vlan" "subject" {
  comments    = "zzconformance11340"
  description = "zzconformance11334"
  group_id    = netbox_vlan_group.dep_2.id
  name        = "zzconformance11326"
  owner_id    = netbox_owner.dep_6.id
  qinq_role   = "svlan"
  role_id     = netbox_role.dep_4.id
  site_id     = netbox_site.dep_1.id
  status      = "active"
  tags        = [netbox_tag.dep_7.name]
  tenant_id   = netbox_tenant.dep_3.id
  vid         = 1
}
