resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9501"
  slug = "zzconformance9502"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9503"
  slug            = "zzconformance9504"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance9506"
  slug = "zzconformance9507"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance9509"
  slug = "zzconformance9510"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance9515"
  slug = "zzconformance9516"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance9517"
  slug            = "zzconformance9518"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance9520"
  slug = "zzconformance9521"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance9523"
  slug = "zzconformance9524"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_module_bay" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "zzconformance9525"
}

resource "netbox_manufacturer" "dep_12" {
  name = "zzconformance9528"
  slug = "zzconformance9529"
}

resource "netbox_module_type" "dep_13" {
  manufacturer_id = netbox_manufacturer.dep_12.id
  model           = "zzconformance9530"
}

resource "netbox_module" "subject" {
  device_id      = netbox_device.dep_10.id
  module_bay_id  = netbox_module_bay.dep_11.id
  module_type_id = netbox_module_type.dep_13.id
}
