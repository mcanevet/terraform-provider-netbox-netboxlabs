resource "netbox_site" "dep_1" {
  name = "zzconformance9661"
  slug = "zzconformance9662"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance9667"
  slug = "zzconformance9668"
}

resource "netbox_location" "dep_3" {
  name    = "zzconformance9664"
  site_id = netbox_site.dep_2.id
  slug    = "zzconformance9665"
}

resource "netbox_rack_group" "dep_4" {
  name = "zzconformance9670"
  slug = "zzconformance9671"
}

resource "netbox_tenant" "dep_5" {
  name = "zzconformance9673"
  slug = "zzconformance9674"
}

resource "netbox_rack_role" "dep_6" {
  name = "zzconformance9677"
  slug = "zzconformance9678"
}

resource "netbox_owner_group" "dep_7" {
  name = "zzconformance9699"
}

resource "netbox_owner" "dep_8" {
  group_id = netbox_owner_group.dep_7.id
  name     = "zzconformance9697"
}

resource "netbox_tag" "dep_9" {
  name = "zzconformance9702"
  slug = "zzconformance9703"
}

resource "netbox_rack" "subject" {
  airflow        = "front-to-rear"
  asset_tag      = "zzconformance9680"
  comments       = "zzconformance9700"
  desc_units     = false
  description    = "zzconformance9695"
  facility_id    = "zzconformance9659"
  form_factor    = "2-post-frame"
  group_id       = netbox_rack_group.dep_4.id
  location_id    = netbox_location.dep_3.id
  max_weight     = 9686
  mounting_depth = 9693
  name           = "zzconformance9658"
  outer_depth    = 9691
  outer_height   = 9690
  outer_unit     = "mm"
  outer_width    = 9689
  owner_id       = netbox_owner.dep_8.id
  role_id        = netbox_rack_role.dep_6.id
  serial         = "zzconformance9679"
  site_id        = netbox_site.dep_2.id
  starting_unit  = 9684
  status         = "reserved"
  tags           = [netbox_tag.dep_9.name]
  tenant_id      = netbox_tenant.dep_5.id
  u_height       = 1
  weight         = 1.0
  weight_unit    = "kg"
  width          = 10
}
