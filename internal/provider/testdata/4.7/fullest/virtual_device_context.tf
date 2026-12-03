resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance14288"
  slug = "zzconformance14289"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance14290"
  slug            = "zzconformance14291"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance14293"
  slug = "zzconformance14294"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance14296"
  slug = "zzconformance14297"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_tenant" "dep_6" {
  name = "zzconformance14300"
  slug = "zzconformance14301"
}

resource "netbox_owner_group" "dep_7" {
  name = "zzconformance14307"
}

resource "netbox_owner" "dep_8" {
  group_id = netbox_owner_group.dep_7.id
  name     = "zzconformance14305"
}

resource "netbox_tag" "dep_9" {
  name = "zzconformance14310"
  slug = "zzconformance14311"
}

resource "netbox_virtual_device_context" "subject" {
  comments    = "zzconformance14308"
  description = "zzconformance14303"
  device_id   = netbox_device.dep_5.id
  identifier  = 14298
  name        = "zzconformance14284"
  owner_id    = netbox_owner.dep_8.id
  status      = "active"
  tags        = [netbox_tag.dep_9.name]
  tenant_id   = netbox_tenant.dep_6.id
}
