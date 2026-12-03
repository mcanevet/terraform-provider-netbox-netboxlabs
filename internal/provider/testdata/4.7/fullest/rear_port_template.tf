resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance12276"
  slug = "zzconformance12277"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance12278"
  slug            = "zzconformance12279"
}

resource "netbox_rear_port_template" "subject" {
  color          = "002ffb"
  description    = "zzconformance12285"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance12281"
  name           = "zzconformance12280"
  positions      = 1
  type           = "8p8c"
}
