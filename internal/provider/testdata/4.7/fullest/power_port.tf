resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance11052"
  slug = "zzconformance11053"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance11054"
  slug            = "zzconformance11055"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance11057"
  slug = "zzconformance11058"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance11060"
  slug = "zzconformance11061"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance11066"
  slug = "zzconformance11067"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance11068"
  slug            = "zzconformance11069"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance11071"
  slug = "zzconformance11072"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance11074"
  slug = "zzconformance11075"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance11080"
  slug = "zzconformance11081"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance11082"
  slug            = "zzconformance11083"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance11085"
  slug = "zzconformance11086"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance11088"
  slug = "zzconformance11089"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance11090"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance11093"
  slug = "zzconformance11094"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance11095"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance11105"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance11103"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance11107"
  slug = "zzconformance11108"
}

resource "netbox_power_port" "subject" {
  description    = "zzconformance11100"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance11097"
  mark_connected = false
  maximum_draw   = 11099
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance11096"
  owner_id       = netbox_owner.dep_21.id
  tags           = [netbox_tag.dep_22.name]
  type           = "iec-60320-c6"
}
