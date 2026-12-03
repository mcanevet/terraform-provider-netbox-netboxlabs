resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance11038"
  slug = "zzconformance11039"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance11040"
  slug            = "zzconformance11041"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance11043"
  slug = "zzconformance11044"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance11046"
  slug = "zzconformance11047"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_power_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance11048"
}
