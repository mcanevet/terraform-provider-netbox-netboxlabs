resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4249"
  slug = "zzconformance4250"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4251"
  slug            = "zzconformance4252"
  subdevice_role  = "parent"
}

resource "netbox_device_bay_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance4253"
}
