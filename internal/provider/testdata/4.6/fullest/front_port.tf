resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3774"
  slug = "zzconformance3775"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3776"
  slug            = "zzconformance3777"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance3779"
  slug = "zzconformance3780"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance3782"
  slug = "zzconformance3783"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance3788"
  slug = "zzconformance3789"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance3790"
  slug            = "zzconformance3791"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance3793"
  slug = "zzconformance3794"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance3796"
  slug = "zzconformance3797"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance3802"
  slug = "zzconformance3803"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance3804"
  slug            = "zzconformance3805"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance3807"
  slug = "zzconformance3808"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance3810"
  slug = "zzconformance3811"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance3812"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance3815"
  slug = "zzconformance3816"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance3817"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance3828"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance3826"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance3830"
  slug = "zzconformance3831"
}

resource "netbox_front_port" "subject" {
  color          = "000eed"
  description    = "zzconformance3823"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance3819"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance3818"
  owner_id       = netbox_owner.dep_21.id
  positions      = 1
  tags           = [netbox_tag.dep_22.name]
  type           = "8p8c"
}
