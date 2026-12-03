resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3233"
  slug = "zzconformance3234"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3235"
  slug            = "zzconformance3236"
  subdevice_role  = "parent"
}

resource "netbox_device_bay_template" "subject" {
  description    = "zzconformance3240"
  device_type_id = netbox_device_type.dep_2.id
  enabled        = false
  label          = "zzconformance3238"
  name           = "zzconformance3237"
}
