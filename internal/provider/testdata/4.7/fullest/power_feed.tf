resource "netbox_site" "dep_1" {
  name = "zzconformance10376"
  slug = "zzconformance10377"
}

resource "netbox_power_panel" "dep_2" {
  name    = "zzconformance10378"
  site_id = netbox_site.dep_1.id
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance10390"
  slug = "zzconformance10391"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance10395"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance10393"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance10398"
  slug = "zzconformance10399"
}

resource "netbox_power_feed" "subject" {
  amperage        = 10385
  comments        = "zzconformance10396"
  description     = "zzconformance10388"
  mark_connected  = false
  max_utilization = 1
  name            = "zzconformance10379"
  owner_id        = netbox_owner.dep_5.id
  phase           = "single-phase"
  power_panel_id  = netbox_power_panel.dep_2.id
  status          = "offline"
  supply          = "ac"
  tags            = [netbox_tag.dep_6.name]
  tenant_id       = netbox_tenant.dep_3.id
  type            = "primary"
  voltage         = 10384
}
