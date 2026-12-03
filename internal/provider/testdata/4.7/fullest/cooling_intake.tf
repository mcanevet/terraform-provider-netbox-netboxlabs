resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance2496"
  slug = "zzconformance2497"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance2498"
  slug            = "zzconformance2499"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance2501"
  slug = "zzconformance2502"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance2504"
  slug = "zzconformance2505"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance2510"
  slug = "zzconformance2511"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance2512"
  slug            = "zzconformance2513"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance2515"
  slug = "zzconformance2516"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance2518"
  slug = "zzconformance2519"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance2524"
  slug = "zzconformance2525"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance2526"
  slug            = "zzconformance2527"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance2529"
  slug = "zzconformance2530"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance2532"
  slug = "zzconformance2533"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance2534"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance2537"
  slug = "zzconformance2538"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance2539"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_manufacturer" "dep_20" {
  name = "zzconformance2551"
  slug = "zzconformance2552"
}

resource "netbox_device_type" "dep_21" {
  manufacturer_id = netbox_manufacturer.dep_20.id
  model           = "zzconformance2553"
  slug            = "zzconformance2554"
}

resource "netbox_device_role" "dep_22" {
  name = "zzconformance2556"
  slug = "zzconformance2557"
}

resource "netbox_site" "dep_23" {
  name = "zzconformance2559"
  slug = "zzconformance2560"
}

resource "netbox_device" "dep_24" {
  device_type_id = netbox_device_type.dep_21.id
  role_id        = netbox_device_role.dep_22.id
  site_id        = netbox_site.dep_23.id
}

resource "netbox_cooling_outflow" "dep_25" {
  device_id = netbox_device.dep_24.id
  name      = "zzconformance2561"
}

resource "netbox_owner_group" "dep_26" {
  name = "zzconformance2566"
}

resource "netbox_owner" "dep_27" {
  group_id = netbox_owner_group.dep_26.id
  name     = "zzconformance2564"
}

resource "netbox_tag" "dep_28" {
  name = "zzconformance2568"
  slug = "zzconformance2569"
}

resource "netbox_cooling_intake" "subject" {
  cooling_outflow_id = netbox_cooling_outflow.dep_25.id
  description        = "zzconformance2562"
  device_id          = netbox_device.dep_5.id
  diameter           = 1.0
  diameter_unit      = "mm"
  label              = "zzconformance2541"
  max_flow           = 1.0
  max_flow_unit      = "lpm"
  module_id          = netbox_module.dep_19.id
  name               = "zzconformance2540"
  owner_id           = netbox_owner.dep_27.id
  tags               = [netbox_tag.dep_28.name]
  type               = "uqd"
}
