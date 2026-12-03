resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7794"
  slug = "zzconformance7795"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7796"
  slug            = "zzconformance7797"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance7799"
  slug = "zzconformance7800"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance7802"
  slug = "zzconformance7803"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_module_bay" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance7804"
}
