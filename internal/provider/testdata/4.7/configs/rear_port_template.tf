resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance12270"
  slug = "zzconformance12271"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance12272"
  slug            = "zzconformance12273"
}

resource "netbox_rear_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance12266"
  type           = "8p8c"
}
