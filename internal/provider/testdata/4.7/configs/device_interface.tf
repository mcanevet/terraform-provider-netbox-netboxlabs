resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7662"
  slug = "zzconformance7663"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7664"
  slug            = "zzconformance7665"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance7667"
  slug = "zzconformance7668"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance7670"
  slug = "zzconformance7671"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance7672"
  type      = "virtual"
}
