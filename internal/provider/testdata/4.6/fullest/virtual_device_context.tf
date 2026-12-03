resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance12260"
  slug = "zzconformance12261"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance12262"
  slug            = "zzconformance12263"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance12265"
  slug = "zzconformance12266"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance12268"
  slug = "zzconformance12269"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_tenant" "dep_6" {
  name = "zzconformance12272"
  slug = "zzconformance12273"
}

resource "netbox_owner_group" "dep_7" {
  name = "zzconformance12279"
}

resource "netbox_owner" "dep_8" {
  group_id = netbox_owner_group.dep_7.id
  name     = "zzconformance12277"
}

resource "netbox_tag" "dep_9" {
  name = "zzconformance12282"
  slug = "zzconformance12283"
}

resource "netbox_virtual_device_context" "subject" {
  comments    = "zzconformance12280"
  description = "zzconformance12275"
  device_id   = netbox_device.dep_5.id
  identifier  = 12270
  name        = "zzconformance12256"
  owner_id    = netbox_owner.dep_8.id
  status      = "active"
  tags        = [netbox_tag.dep_9.name]
  tenant_id   = netbox_tenant.dep_6.id
}
