resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9190"
  slug = "zzconformance9191"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9192"
  slug            = "zzconformance9193"
}

resource "netbox_power_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance9187"
}
