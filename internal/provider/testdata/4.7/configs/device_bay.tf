resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4195"
  slug = "zzconformance4196"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4197"
  slug            = "zzconformance4198"
  subdevice_role  = "parent"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance4200"
  slug = "zzconformance4201"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance4203"
  slug = "zzconformance4204"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_bay" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance4205"
}
