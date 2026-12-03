resource "netbox_vrf" "dep_1" {
  name = "zzconformance9272"
}

resource "netbox_tenant" "dep_2" {
  name = "zzconformance9276"
  slug = "zzconformance9277"
}

resource "netbox_vlan" "dep_3" {
  name = "zzconformance9280"
  vid  = 1
}

resource "netbox_role" "dep_4" {
  name = "zzconformance9283"
  slug = "zzconformance9284"
}

resource "netbox_owner_group" "dep_5" {
  name = "zzconformance9291"
}

resource "netbox_owner" "dep_6" {
  group_id = netbox_owner_group.dep_5.id
  name     = "zzconformance9289"
}

resource "netbox_tag" "dep_7" {
  name = "zzconformance9294"
  slug = "zzconformance9295"
}

resource "netbox_site" "dep_8" {
  name = "zzconformance9299"
  slug = "zzconformance9300"
}

resource "netbox_location" "dep_9" {
  name    = "zzconformance9296"
  site_id = netbox_site.dep_8.id
  slug    = "zzconformance9297"
}

resource "netbox_prefix" "subject" {
  comments      = "zzconformance9292"
  description   = "zzconformance9287"
  is_pool       = false
  mark_utilized = false
  owner_id      = netbox_owner.dep_6.id
  prefix        = "10.36.54.0/24"
  role_id       = netbox_role.dep_4.id
  scope_id      = netbox_location.dep_9.id
  scope_type    = "dcim.location"
  status        = "container"
  tags          = [netbox_tag.dep_7.name]
  tenant_id     = netbox_tenant.dep_2.id
  vlan_id       = netbox_vlan.dep_3.id
  vrf_id        = netbox_vrf.dep_1.id
}
