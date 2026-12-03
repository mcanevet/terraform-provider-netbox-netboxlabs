resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10586"
  slug = "zzconformance10587"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10588"
  slug            = "zzconformance10589"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance10591"
  slug = "zzconformance10592"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance10594"
  slug = "zzconformance10595"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance10600"
  slug = "zzconformance10601"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance10602"
  slug            = "zzconformance10603"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance10605"
  slug = "zzconformance10606"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance10608"
  slug = "zzconformance10609"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance10614"
  slug = "zzconformance10615"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance10616"
  slug            = "zzconformance10617"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance10619"
  slug = "zzconformance10620"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance10622"
  slug = "zzconformance10623"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance10624"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance10627"
  slug = "zzconformance10628"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance10629"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_manufacturer" "dep_20" {
  name = "zzconformance10639"
  slug = "zzconformance10640"
}

resource "netbox_device_type" "dep_21" {
  manufacturer_id = netbox_manufacturer.dep_20.id
  model           = "zzconformance10641"
  slug            = "zzconformance10642"
}

resource "netbox_device_role" "dep_22" {
  name = "zzconformance10644"
  slug = "zzconformance10645"
}

resource "netbox_site" "dep_23" {
  name = "zzconformance10647"
  slug = "zzconformance10648"
}

resource "netbox_device" "dep_24" {
  device_type_id = netbox_device_type.dep_21.id
  role_id        = netbox_device_role.dep_22.id
  site_id        = netbox_site.dep_23.id
}

resource "netbox_power_port" "dep_25" {
  device_id = netbox_device.dep_24.id
  name      = "zzconformance10649"
}

resource "netbox_owner_group" "dep_26" {
  name = "zzconformance10656"
}

resource "netbox_owner" "dep_27" {
  group_id = netbox_owner_group.dep_26.id
  name     = "zzconformance10654"
}

resource "netbox_tag" "dep_28" {
  name = "zzconformance10658"
  slug = "zzconformance10659"
}

resource "netbox_power_outlet" "subject" {
  color          = "00298a"
  description    = "zzconformance10651"
  device_id      = netbox_device.dep_24.id
  feed_leg       = "A"
  label          = "zzconformance10631"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance10630"
  owner_id       = netbox_owner.dep_27.id
  power_port_id  = netbox_power_port.dep_25.id
  status         = "enabled"
  tags           = [netbox_tag.dep_28.name]
  type           = "iec-60320-c5"
}
