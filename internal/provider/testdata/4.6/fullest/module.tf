resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7616"
  slug = "zzconformance7617"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7618"
  slug            = "zzconformance7619"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance7621"
  slug = "zzconformance7622"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance7624"
  slug = "zzconformance7625"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance7630"
  slug = "zzconformance7631"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance7632"
  slug            = "zzconformance7633"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance7635"
  slug = "zzconformance7636"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance7638"
  slug = "zzconformance7639"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_module_bay" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "zzconformance7640"
}

resource "netbox_manufacturer" "dep_12" {
  name = "zzconformance7643"
  slug = "zzconformance7644"
}

resource "netbox_module_type" "dep_13" {
  manufacturer_id = netbox_manufacturer.dep_12.id
  model           = "zzconformance7645"
}

resource "netbox_owner_group" "dep_14" {
  name = "zzconformance7653"
}

resource "netbox_owner" "dep_15" {
  group_id = netbox_owner_group.dep_14.id
  name     = "zzconformance7651"
}

resource "netbox_tag" "dep_16" {
  name = "zzconformance7656"
  slug = "zzconformance7657"
}

resource "netbox_module" "subject" {
  asset_tag      = "zzconformance7648"
  comments       = "zzconformance7654"
  description    = "zzconformance7649"
  device_id      = netbox_device.dep_10.id
  module_bay_id  = netbox_module_bay.dep_11.id
  module_type_id = netbox_module_type.dep_13.id
  owner_id       = netbox_owner.dep_15.id
  serial         = "zzconformance7647"
  status         = "offline"
  tags           = [netbox_tag.dep_16.name]
}
