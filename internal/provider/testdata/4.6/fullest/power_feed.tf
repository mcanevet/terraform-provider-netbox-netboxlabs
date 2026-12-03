resource "netbox_site" "dep_1" {
  name = "zzconformance8374"
  slug = "zzconformance8375"
}

resource "netbox_power_panel" "dep_2" {
  name    = "zzconformance8376"
  site_id = netbox_site.dep_1.id
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance8388"
  slug = "zzconformance8389"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance8393"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance8391"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance8396"
  slug = "zzconformance8397"
}

resource "netbox_power_feed" "subject" {
  amperage        = 8383
  comments        = "zzconformance8394"
  description     = "zzconformance8386"
  mark_connected  = false
  max_utilization = 1
  name            = "zzconformance8377"
  owner_id        = netbox_owner.dep_5.id
  phase           = "single-phase"
  power_panel_id  = netbox_power_panel.dep_2.id
  status          = "offline"
  supply          = "ac"
  tags            = [netbox_tag.dep_6.name]
  tenant_id       = netbox_tenant.dep_3.id
  type            = "primary"
  voltage         = 8382
}
