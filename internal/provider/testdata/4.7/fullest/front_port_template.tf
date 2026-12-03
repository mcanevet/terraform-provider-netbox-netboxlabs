resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4924"
  slug = "zzconformance4925"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4926"
  slug            = "zzconformance4927"
}

resource "netbox_front_port_template" "subject" {
  color          = "001343"
  description    = "zzconformance4933"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance4929"
  name           = "zzconformance4928"
  positions      = 1
  type           = "8p8c"
}
