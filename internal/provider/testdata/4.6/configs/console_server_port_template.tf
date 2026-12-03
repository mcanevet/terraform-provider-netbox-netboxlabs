resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1916"
  slug = "zzconformance1917"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1918"
  slug            = "zzconformance1919"
}

resource "netbox_console_server_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance1913"
}
