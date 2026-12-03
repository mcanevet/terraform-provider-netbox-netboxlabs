resource "netbox_vrf" "dep_1" {
  name = "zzconformance11274"
}

resource "netbox_tenant" "dep_2" {
  name = "zzconformance11278"
  slug = "zzconformance11279"
}

resource "netbox_vlan" "dep_3" {
  name = "zzconformance11282"
  vid  = 1
}

resource "netbox_role" "dep_4" {
  name = "zzconformance11285"
  slug = "zzconformance11286"
}

resource "netbox_owner_group" "dep_5" {
  name = "zzconformance11293"
}

resource "netbox_owner" "dep_6" {
  group_id = netbox_owner_group.dep_5.id
  name     = "zzconformance11291"
}

resource "netbox_tag" "dep_7" {
  name = "zzconformance11296"
  slug = "zzconformance11297"
}

resource "netbox_site" "dep_8" {
  name = "zzconformance11301"
  slug = "zzconformance11302"
}

resource "netbox_location" "dep_9" {
  name    = "zzconformance11298"
  site_id = netbox_site.dep_8.id
  slug    = "zzconformance11299"
}

resource "netbox_prefix" "subject" {
  comments      = "zzconformance11294"
  description   = "zzconformance11289"
  is_pool       = false
  mark_utilized = false
  owner_id      = netbox_owner.dep_6.id
  prefix        = "10.44.8.0/24"
  role_id       = netbox_role.dep_4.id
  scope_id      = netbox_location.dep_9.id
  scope_type    = "dcim.location"
  status        = "container"
  tags          = [netbox_tag.dep_7.name]
  tenant_id     = netbox_tenant.dep_2.id
  vlan_id       = netbox_vlan.dep_3.id
  vrf_id        = netbox_vrf.dep_1.id
}
