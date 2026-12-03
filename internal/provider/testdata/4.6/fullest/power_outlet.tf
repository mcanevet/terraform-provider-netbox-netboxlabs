resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8584"
  slug = "zzconformance8585"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8586"
  slug            = "zzconformance8587"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance8589"
  slug = "zzconformance8590"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance8592"
  slug = "zzconformance8593"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance8598"
  slug = "zzconformance8599"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance8600"
  slug            = "zzconformance8601"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance8603"
  slug = "zzconformance8604"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance8606"
  slug = "zzconformance8607"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance8612"
  slug = "zzconformance8613"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance8614"
  slug            = "zzconformance8615"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance8617"
  slug = "zzconformance8618"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance8620"
  slug = "zzconformance8621"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance8622"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance8625"
  slug = "zzconformance8626"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance8627"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_manufacturer" "dep_20" {
  name = "zzconformance8637"
  slug = "zzconformance8638"
}

resource "netbox_device_type" "dep_21" {
  manufacturer_id = netbox_manufacturer.dep_20.id
  model           = "zzconformance8639"
  slug            = "zzconformance8640"
}

resource "netbox_device_role" "dep_22" {
  name = "zzconformance8642"
  slug = "zzconformance8643"
}

resource "netbox_site" "dep_23" {
  name = "zzconformance8645"
  slug = "zzconformance8646"
}

resource "netbox_device" "dep_24" {
  device_type_id = netbox_device_type.dep_21.id
  role_id        = netbox_device_role.dep_22.id
  site_id        = netbox_site.dep_23.id
}

resource "netbox_power_port" "dep_25" {
  device_id = netbox_device.dep_24.id
  name      = "zzconformance8647"
}

resource "netbox_owner_group" "dep_26" {
  name = "zzconformance8654"
}

resource "netbox_owner" "dep_27" {
  group_id = netbox_owner_group.dep_26.id
  name     = "zzconformance8652"
}

resource "netbox_tag" "dep_28" {
  name = "zzconformance8656"
  slug = "zzconformance8657"
}

resource "netbox_power_outlet" "subject" {
  color          = "0021b8"
  description    = "zzconformance8649"
  device_id      = netbox_device.dep_24.id
  feed_leg       = "A"
  label          = "zzconformance8629"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance8628"
  owner_id       = netbox_owner.dep_27.id
  power_port_id  = netbox_power_port.dep_25.id
  status         = "enabled"
  tags           = [netbox_tag.dep_28.name]
  type           = "iec-60320-c5"
}
