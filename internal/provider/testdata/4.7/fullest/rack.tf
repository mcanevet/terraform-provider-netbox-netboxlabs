resource "netbox_site" "dep_1" {
  name = "zzconformance11669"
  slug = "zzconformance11670"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance11675"
  slug = "zzconformance11676"
}

resource "netbox_location" "dep_3" {
  name    = "zzconformance11672"
  site_id = netbox_site.dep_2.id
  slug    = "zzconformance11673"
}

resource "netbox_rack_group" "dep_4" {
  name = "zzconformance11678"
  slug = "zzconformance11679"
}

resource "netbox_tenant" "dep_5" {
  name = "zzconformance11681"
  slug = "zzconformance11682"
}

resource "netbox_rack_role" "dep_6" {
  name = "zzconformance11685"
  slug = "zzconformance11686"
}

resource "netbox_owner_group" "dep_7" {
  name = "zzconformance11709"
}

resource "netbox_owner" "dep_8" {
  group_id = netbox_owner_group.dep_7.id
  name     = "zzconformance11707"
}

resource "netbox_tag" "dep_9" {
  name = "zzconformance11712"
  slug = "zzconformance11713"
}

resource "netbox_rack" "subject" {
  airflow            = "front-to-rear"
  asset_tag          = "zzconformance11688"
  comments           = "zzconformance11710"
  cooling_capability = "air-only"
  cooling_capacity   = 1.0
  desc_units         = false
  description        = "zzconformance11705"
  facility_id        = "zzconformance11667"
  form_factor        = "2-post-frame"
  group_id           = netbox_rack_group.dep_4.id
  location_id        = netbox_location.dep_3.id
  max_weight         = 11694
  mounting_depth     = 11701
  name               = "zzconformance11666"
  outer_depth        = 11699
  outer_height       = 11698
  outer_unit         = "mm"
  outer_width        = 11697
  owner_id           = netbox_owner.dep_8.id
  role_id            = netbox_rack_role.dep_6.id
  serial             = "zzconformance11687"
  site_id            = netbox_site.dep_2.id
  starting_unit      = 11692
  status             = "reserved"
  tags               = [netbox_tag.dep_9.name]
  tenant_id          = netbox_tenant.dep_5.id
  u_height           = 1
  weight             = 1.0
  weight_unit        = "kg"
  width              = 10
}
