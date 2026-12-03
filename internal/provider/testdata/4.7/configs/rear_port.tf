resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance12121"
  slug = "zzconformance12122"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance12123"
  slug            = "zzconformance12124"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance12126"
  slug = "zzconformance12127"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance12129"
  slug = "zzconformance12130"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_rear_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance12131"
  type      = "8p8c"
}
