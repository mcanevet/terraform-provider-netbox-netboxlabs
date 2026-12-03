resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7808"
  slug = "zzconformance7809"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7810"
  slug            = "zzconformance7811"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance7813"
  slug = "zzconformance7814"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance7816"
  slug = "zzconformance7817"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance7822"
  slug = "zzconformance7823"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance7824"
  slug            = "zzconformance7825"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance7827"
  slug = "zzconformance7828"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance7830"
  slug = "zzconformance7831"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance7836"
  slug = "zzconformance7837"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance7838"
  slug            = "zzconformance7839"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance7841"
  slug = "zzconformance7842"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance7844"
  slug = "zzconformance7845"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance7846"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance7849"
  slug = "zzconformance7850"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance7851"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance7860"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance7858"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance7862"
  slug = "zzconformance7863"
}

resource "netbox_module_bay" "subject" {
  description = "zzconformance7856"
  device_id   = netbox_device.dep_5.id
  enabled     = false
  label       = "zzconformance7853"
  module_id   = netbox_module.dep_19.id
  name        = "zzconformance7852"
  owner_id    = netbox_owner.dep_21.id
  position    = "zzconformance7854"
  tags        = [netbox_tag.dep_22.name]
}
