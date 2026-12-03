resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10105"
  slug = "zzconformance10106"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10107"
  slug            = "zzconformance10108"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance10110"
  slug = "zzconformance10111"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance10113"
  slug = "zzconformance10114"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_rear_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance10115"
  type      = "8p8c"
}
