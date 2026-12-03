resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9196"
  slug = "zzconformance9197"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9198"
  slug            = "zzconformance9199"
}

resource "netbox_power_port_template" "subject" {
  description    = "zzconformance9204"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance9201"
  maximum_draw   = 9203
  name           = "zzconformance9200"
  type           = "iec-60320-c6"
}
