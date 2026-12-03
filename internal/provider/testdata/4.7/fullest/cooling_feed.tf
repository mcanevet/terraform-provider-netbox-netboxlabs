resource "netbox_site" "dep_1" {
  name = "zzconformance2289"
  slug = "zzconformance2290"
}

resource "netbox_cooling_source" "dep_2" {
  name    = "zzconformance2291"
  site_id = netbox_site.dep_1.id
  type    = "chiller"
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance2300"
  slug = "zzconformance2301"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance2305"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance2303"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance2308"
  slug = "zzconformance2309"
}

resource "netbox_cooling_feed" "subject" {
  comments          = "zzconformance2306"
  cooling_capacity  = 1.0
  cooling_source_id = netbox_cooling_source.dep_2.id
  description       = "zzconformance2298"
  max_flow          = 1.0
  max_flow_unit     = "lpm"
  name              = "zzconformance2293"
  owner_id          = netbox_owner.dep_5.id
  status            = "offline"
  tags              = [netbox_tag.dep_6.name]
  tenant_id         = netbox_tenant.dep_3.id
}
