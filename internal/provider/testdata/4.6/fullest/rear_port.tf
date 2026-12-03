resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10120"
  slug = "zzconformance10121"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10122"
  slug            = "zzconformance10123"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance10125"
  slug = "zzconformance10126"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance10128"
  slug = "zzconformance10129"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance10134"
  slug = "zzconformance10135"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance10136"
  slug            = "zzconformance10137"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance10139"
  slug = "zzconformance10140"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance10142"
  slug = "zzconformance10143"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance10148"
  slug = "zzconformance10149"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance10150"
  slug            = "zzconformance10151"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance10153"
  slug = "zzconformance10154"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance10156"
  slug = "zzconformance10157"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance10158"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance10161"
  slug = "zzconformance10162"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance10163"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance10174"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance10172"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance10176"
  slug = "zzconformance10177"
}

resource "netbox_rear_port" "subject" {
  color          = "0027b7"
  description    = "zzconformance10169"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance10165"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance10164"
  owner_id       = netbox_owner.dep_21.id
  positions      = 1
  tags           = [netbox_tag.dep_22.name]
  type           = "8p8c"
}
