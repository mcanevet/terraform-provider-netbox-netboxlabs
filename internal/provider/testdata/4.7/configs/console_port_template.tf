resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1643"
  slug = "zzconformance1644"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1645"
  slug            = "zzconformance1646"
}

resource "netbox_console_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance1640"
}
