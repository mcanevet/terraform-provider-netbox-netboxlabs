resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1649"
  slug = "zzconformance1650"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1651"
  slug            = "zzconformance1652"
}

resource "netbox_console_port_template" "subject" {
  description    = "zzconformance1656"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance1654"
  name           = "zzconformance1653"
  type           = "de-9"
}
