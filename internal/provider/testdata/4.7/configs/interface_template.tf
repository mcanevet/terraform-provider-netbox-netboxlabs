resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8130"
  slug = "zzconformance8131"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8132"
  slug            = "zzconformance8133"
}

resource "netbox_interface_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance8126"
  type           = "virtual"
}
