resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1939"
  slug = "zzconformance1940"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1941"
  slug            = "zzconformance1942"
}

resource "netbox_console_server_port_template" "subject" {
  description    = "zzconformance1946"
  device_type_id = netbox_device_type.dep_2.id
  label          = "zzconformance1944"
  name           = "zzconformance1943"
  type           = "de-9"
}
