resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance5924"
  slug = "zzconformance5925"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance5926"
  slug            = "zzconformance5927"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance5929"
  slug = "zzconformance5930"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance5932"
  slug = "zzconformance5933"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance5934"
  type      = "virtual"
}
