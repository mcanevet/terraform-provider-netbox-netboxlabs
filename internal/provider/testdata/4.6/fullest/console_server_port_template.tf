resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1922"
  slug = "zzconformance1923"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1924"
  slug            = "zzconformance1925"
}

resource "netbox_console_server_port_template" "subject" {
  description    = "zzconformance1929"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance1927"
  name           = "zzconformance1926"
  type           = "de-9"
}
