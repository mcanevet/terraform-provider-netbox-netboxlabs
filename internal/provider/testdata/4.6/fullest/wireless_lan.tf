resource "netbox_wireless_lan_group" "dep_1" {
  name = "zzconformance12906"
  slug = "zzconformance12907"
}

resource "netbox_vlan" "dep_2" {
  name = "zzconformance12911"
  vid  = 1
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance12915"
  slug = "zzconformance12916"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance12923"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance12921"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance12926"
  slug = "zzconformance12927"
}

resource "netbox_site" "dep_7" {
  name = "zzconformance12931"
  slug = "zzconformance12932"
}

resource "netbox_location" "dep_8" {
  name    = "zzconformance12928"
  site_id = netbox_site.dep_7.id
  slug    = "zzconformance12929"
}

resource "netbox_wireless_lan" "subject" {
  auth_cipher = "auto"
  auth_psk    = "zzconformance12919"
  auth_type   = "open"
  comments    = "zzconformance12924"
  description = "zzconformance12904"
  group_id    = netbox_wireless_lan_group.dep_1.id
  owner_id    = netbox_owner.dep_5.id
  scope_id    = netbox_location.dep_8.id
  scope_type  = "dcim.location"
  ssid        = "zzconformance12903"
  status      = "active"
  tags        = [netbox_tag.dep_6.name]
  tenant_id   = netbox_tenant.dep_3.id
  vlan_id     = netbox_vlan.dep_2.id
}
