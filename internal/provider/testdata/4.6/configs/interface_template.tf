resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance6212"
  slug = "zzconformance6213"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance6214"
  slug            = "zzconformance6215"
}

resource "netbox_interface_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance6208"
  type           = "virtual"
}
