resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance11198"
  slug = "zzconformance11199"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance11200"
  slug            = "zzconformance11201"
}

resource "netbox_power_port_template" "subject" {
  description    = "zzconformance11206"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance11203"
  maximum_draw   = 11205
  name           = "zzconformance11202"
  type           = "iec-60320-c6"
}
