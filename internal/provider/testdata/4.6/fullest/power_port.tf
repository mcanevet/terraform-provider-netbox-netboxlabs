resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9050"
  slug = "zzconformance9051"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9052"
  slug            = "zzconformance9053"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance9055"
  slug = "zzconformance9056"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance9058"
  slug = "zzconformance9059"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance9064"
  slug = "zzconformance9065"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance9066"
  slug            = "zzconformance9067"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance9069"
  slug = "zzconformance9070"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance9072"
  slug = "zzconformance9073"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance9078"
  slug = "zzconformance9079"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance9080"
  slug            = "zzconformance9081"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance9083"
  slug = "zzconformance9084"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance9086"
  slug = "zzconformance9087"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance9088"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance9091"
  slug = "zzconformance9092"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance9093"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance9103"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance9101"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance9105"
  slug = "zzconformance9106"
}

resource "netbox_power_port" "subject" {
  description    = "zzconformance9098"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance9095"
  mark_connected = false
  maximum_draw   = 9097
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance9094"
  owner_id       = netbox_owner.dep_21.id
  tags           = [netbox_tag.dep_22.name]
  type           = "iec-60320-c6"
}
