resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance2860"
  slug = "zzconformance2861"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance2862"
  slug            = "zzconformance2863"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance2865"
  slug = "zzconformance2866"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance2868"
  slug = "zzconformance2869"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance2874"
  slug = "zzconformance2875"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance2876"
  slug            = "zzconformance2877"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance2879"
  slug = "zzconformance2880"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance2882"
  slug = "zzconformance2883"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance2888"
  slug = "zzconformance2889"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance2890"
  slug            = "zzconformance2891"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance2893"
  slug = "zzconformance2894"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance2896"
  slug = "zzconformance2897"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance2898"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance2901"
  slug = "zzconformance2902"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance2903"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_manufacturer" "dep_20" {
  name = "zzconformance2913"
  slug = "zzconformance2914"
}

resource "netbox_device_type" "dep_21" {
  manufacturer_id = netbox_manufacturer.dep_20.id
  model           = "zzconformance2915"
  slug            = "zzconformance2916"
}

resource "netbox_device_role" "dep_22" {
  name = "zzconformance2918"
  slug = "zzconformance2919"
}

resource "netbox_site" "dep_23" {
  name = "zzconformance2921"
  slug = "zzconformance2922"
}

resource "netbox_device" "dep_24" {
  device_type_id = netbox_device_type.dep_21.id
  role_id        = netbox_device_role.dep_22.id
  site_id        = netbox_site.dep_23.id
}

resource "netbox_cooling_intake" "dep_25" {
  device_id = netbox_device.dep_24.id
  name      = "zzconformance2923"
}

resource "netbox_owner_group" "dep_26" {
  name = "zzconformance2928"
}

resource "netbox_owner" "dep_27" {
  group_id = netbox_owner_group.dep_26.id
  name     = "zzconformance2926"
}

resource "netbox_tag" "dep_28" {
  name = "zzconformance2930"
  slug = "zzconformance2931"
}

resource "netbox_cooling_outflow" "subject" {
  cooling_intake_id = netbox_cooling_intake.dep_25.id
  description       = "zzconformance2924"
  device_id         = netbox_device.dep_24.id
  diameter          = 1.0
  diameter_unit     = "mm"
  label             = "zzconformance2905"
  module_id         = netbox_module.dep_19.id
  name              = "zzconformance2904"
  owner_id          = netbox_owner.dep_27.id
  tags              = [netbox_tag.dep_28.name]
  type              = "uqd"
}
