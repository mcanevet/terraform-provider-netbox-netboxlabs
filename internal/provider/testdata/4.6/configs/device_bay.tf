resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3172"
  slug = "zzconformance3173"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3174"
  slug            = "zzconformance3175"
  subdevice_role  = "parent"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance3177"
  slug = "zzconformance3178"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance3180"
  slug = "zzconformance3181"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_bay" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance3182"
}
