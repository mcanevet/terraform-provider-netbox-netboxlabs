resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1632"
  slug = "zzconformance1633"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1634"
  slug            = "zzconformance1635"
}

resource "netbox_console_port_template" "subject" {
  description    = "zzconformance1639"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance1637"
  name           = "zzconformance1636"
  type           = "de-9"
}
