resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10260"
  slug = "zzconformance10261"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10262"
  slug            = "zzconformance10263"
}

resource "netbox_rear_port_template" "subject" {
  color          = "00281b"
  description    = "zzconformance10269"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance10265"
  name           = "zzconformance10264"
  positions      = 1
  type           = "8p8c"
}
