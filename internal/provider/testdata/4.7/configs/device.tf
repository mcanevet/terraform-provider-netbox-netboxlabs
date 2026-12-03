resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4015"
  slug = "zzconformance4016"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4017"
  slug            = "zzconformance4018"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance4020"
  slug = "zzconformance4021"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance4023"
  slug = "zzconformance4024"
}

resource "netbox_device" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}
