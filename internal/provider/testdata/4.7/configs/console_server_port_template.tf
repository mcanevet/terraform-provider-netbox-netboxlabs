resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1933"
  slug = "zzconformance1934"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1935"
  slug            = "zzconformance1936"
}

resource "netbox_console_server_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance1930"
}
