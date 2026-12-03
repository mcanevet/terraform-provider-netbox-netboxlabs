resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance14273"
  slug = "zzconformance14274"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance14275"
  slug            = "zzconformance14276"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance14278"
  slug = "zzconformance14279"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance14281"
  slug = "zzconformance14282"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_virtual_device_context" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance14269"
  status    = "active"
}
