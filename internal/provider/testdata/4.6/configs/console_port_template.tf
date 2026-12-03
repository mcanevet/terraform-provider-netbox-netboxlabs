resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1626"
  slug = "zzconformance1627"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1628"
  slug            = "zzconformance1629"
}

resource "netbox_console_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance1623"
}
