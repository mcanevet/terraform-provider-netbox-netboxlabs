resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance11192"
  slug = "zzconformance11193"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance11194"
  slug            = "zzconformance11195"
}

resource "netbox_power_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance11189"
}
