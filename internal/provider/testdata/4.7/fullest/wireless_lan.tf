resource "netbox_wireless_lan_group" "dep_1" {
  name = "zzconformance14855"
  slug = "zzconformance14856"
}

resource "netbox_vlan" "dep_2" {
  name = "zzconformance14860"
  vid  = 1
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance14864"
  slug = "zzconformance14865"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance14872"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance14870"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance14875"
  slug = "zzconformance14876"
}

resource "netbox_site" "dep_7" {
  name = "zzconformance14880"
  slug = "zzconformance14881"
}

resource "netbox_location" "dep_8" {
  name    = "zzconformance14877"
  site_id = netbox_site.dep_7.id
  slug    = "zzconformance14878"
}

resource "netbox_wireless_lan" "subject" {
  auth_cipher = "auto"
  auth_psk    = "zzconformance14868"
  auth_type   = "open"
  comments    = "zzconformance14873"
  description = "zzconformance14853"
  group_id    = netbox_wireless_lan_group.dep_1.id
  owner_id    = netbox_owner.dep_5.id
  scope_id    = netbox_location.dep_8.id
  scope_type  = "dcim.location"
  ssid        = "zzconformance14852"
  status      = "active"
  tags        = [netbox_tag.dep_6.name]
  tenant_id   = netbox_tenant.dep_3.id
  vlan_id     = netbox_vlan.dep_2.id
}
