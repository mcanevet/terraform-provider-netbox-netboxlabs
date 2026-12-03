resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1488"
  slug = "zzconformance1489"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1490"
  slug            = "zzconformance1491"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance1493"
  slug = "zzconformance1494"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1496"
  slug = "zzconformance1497"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_console_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance1498"
}
