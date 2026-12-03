resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3226"
  slug = "zzconformance3227"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3228"
  slug            = "zzconformance3229"
  subdevice_role  = "parent"
}

resource "netbox_device_bay_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance3230"
}
