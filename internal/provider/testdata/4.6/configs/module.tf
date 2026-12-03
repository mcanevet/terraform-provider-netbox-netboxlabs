resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7583"
  slug = "zzconformance7584"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7585"
  slug            = "zzconformance7586"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance7588"
  slug = "zzconformance7589"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance7591"
  slug = "zzconformance7592"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance7597"
  slug = "zzconformance7598"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance7599"
  slug            = "zzconformance7600"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance7602"
  slug = "zzconformance7603"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance7605"
  slug = "zzconformance7606"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_module_bay" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "zzconformance7607"
}

resource "netbox_manufacturer" "dep_12" {
  name = "zzconformance7610"
  slug = "zzconformance7611"
}

resource "netbox_module_type" "dep_13" {
  manufacturer_id = netbox_manufacturer.dep_12.id
  model           = "zzconformance7612"
}

resource "netbox_module" "subject" {
  device_id      = netbox_device.dep_10.id
  module_bay_id  = netbox_module_bay.dep_11.id
  module_type_id = netbox_module_type.dep_13.id
}
