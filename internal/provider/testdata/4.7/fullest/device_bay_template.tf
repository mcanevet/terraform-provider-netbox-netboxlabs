resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4256"
  slug = "zzconformance4257"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4258"
  slug            = "zzconformance4259"
  subdevice_role  = "parent"
}

resource "netbox_device_bay_template" "subject" {
  description    = "zzconformance4263"
  device_type_id = netbox_device_type.dep_2.id
  enabled        = false
  label          = "zzconformance4261"
  name           = "zzconformance4260"
}
