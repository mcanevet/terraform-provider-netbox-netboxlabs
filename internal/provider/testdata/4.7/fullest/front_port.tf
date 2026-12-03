resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4784"
  slug = "zzconformance4785"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4786"
  slug            = "zzconformance4787"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance4789"
  slug = "zzconformance4790"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance4792"
  slug = "zzconformance4793"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance4798"
  slug = "zzconformance4799"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance4800"
  slug            = "zzconformance4801"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance4803"
  slug = "zzconformance4804"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance4806"
  slug = "zzconformance4807"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance4812"
  slug = "zzconformance4813"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance4814"
  slug            = "zzconformance4815"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance4817"
  slug = "zzconformance4818"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance4820"
  slug = "zzconformance4821"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance4822"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance4825"
  slug = "zzconformance4826"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance4827"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance4838"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance4836"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance4840"
  slug = "zzconformance4841"
}

resource "netbox_front_port" "subject" {
  color          = "0012df"
  description    = "zzconformance4833"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance4829"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance4828"
  owner_id       = netbox_owner.dep_21.id
  positions      = 1
  tags           = [netbox_tag.dep_22.name]
  type           = "8p8c"
}
