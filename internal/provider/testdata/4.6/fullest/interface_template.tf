resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance6218"
  slug = "zzconformance6219"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance6220"
  slug            = "zzconformance6221"
}

resource "netbox_manufacturer" "dep_3" {
  name = "zzconformance6233"
  slug = "zzconformance6234"
}

resource "netbox_device_type" "dep_4" {
  manufacturer_id = netbox_manufacturer.dep_3.id
  model           = "zzconformance6235"
  slug            = "zzconformance6236"
}

resource "netbox_interface_template" "dep_5" {
  device_type_id = netbox_device_type.dep_4.id
  name           = "zzconformance6229"
  type           = "virtual"
}

resource "netbox_interface_template" "subject" {
  bridge_id      = netbox_interface_template.dep_5.id
  description    = "zzconformance6227"
  device_type_id = netbox_device_type.dep_4.id
  enabled        = false
  label          = "zzconformance6223"
  mgmt_only      = false
  name           = "zzconformance6222"
  type           = "virtual"
}
