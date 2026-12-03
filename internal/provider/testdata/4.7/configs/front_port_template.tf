resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4918"
  slug = "zzconformance4919"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4920"
  slug            = "zzconformance4921"
}

resource "netbox_front_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance4914"
  type           = "8p8c"
}
