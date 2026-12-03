resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8136"
  slug = "zzconformance8137"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8138"
  slug            = "zzconformance8139"
}

resource "netbox_manufacturer" "dep_3" {
  name = "zzconformance8151"
  slug = "zzconformance8152"
}

resource "netbox_device_type" "dep_4" {
  manufacturer_id = netbox_manufacturer.dep_3.id
  model           = "zzconformance8153"
  slug            = "zzconformance8154"
}

resource "netbox_interface_template" "dep_5" {
  device_type_id = netbox_device_type.dep_4.id
  name           = "zzconformance8147"
  type           = "virtual"
}

resource "netbox_interface_template" "subject" {
  bridge_id      = netbox_interface_template.dep_5.id
  description    = "zzconformance8145"
  device_type_id = netbox_device_type.dep_4.id
  enabled        = false
  label          = "zzconformance8141"
  mgmt_only      = false
  name           = "zzconformance8140"
  type           = "virtual"
}
