resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1505"
  slug = "zzconformance1506"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1507"
  slug            = "zzconformance1508"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance1510"
  slug = "zzconformance1511"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1513"
  slug = "zzconformance1514"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_console_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance1515"
}
