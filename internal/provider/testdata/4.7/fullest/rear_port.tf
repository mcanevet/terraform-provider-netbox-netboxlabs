resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance12136"
  slug = "zzconformance12137"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance12138"
  slug            = "zzconformance12139"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance12141"
  slug = "zzconformance12142"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance12144"
  slug = "zzconformance12145"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance12150"
  slug = "zzconformance12151"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance12152"
  slug            = "zzconformance12153"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance12155"
  slug = "zzconformance12156"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance12158"
  slug = "zzconformance12159"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance12164"
  slug = "zzconformance12165"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance12166"
  slug            = "zzconformance12167"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance12169"
  slug = "zzconformance12170"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance12172"
  slug = "zzconformance12173"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance12174"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance12177"
  slug = "zzconformance12178"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance12179"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance12190"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance12188"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance12192"
  slug = "zzconformance12193"
}

resource "netbox_rear_port" "subject" {
  color          = "002f97"
  description    = "zzconformance12185"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance12181"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance12180"
  owner_id       = netbox_owner.dep_21.id
  positions      = 1
  tags           = [netbox_tag.dep_22.name]
  type           = "8p8c"
}
