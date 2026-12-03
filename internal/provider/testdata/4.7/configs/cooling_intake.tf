resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance2482"
  slug = "zzconformance2483"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance2484"
  slug            = "zzconformance2485"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance2487"
  slug = "zzconformance2488"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance2490"
  slug = "zzconformance2491"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_cooling_intake" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance2492"
}
