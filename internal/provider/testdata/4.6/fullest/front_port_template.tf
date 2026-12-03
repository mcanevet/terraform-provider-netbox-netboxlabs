resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3914"
  slug = "zzconformance3915"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3916"
  slug            = "zzconformance3917"
}

resource "netbox_front_port_template" "subject" {
  color          = "000f51"
  description    = "zzconformance3923"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance3919"
  name           = "zzconformance3918"
  positions      = 1
  type           = "8p8c"
}
