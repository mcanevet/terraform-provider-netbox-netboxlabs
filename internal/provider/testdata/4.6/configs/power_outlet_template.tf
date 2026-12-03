resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8746"
  slug = "zzconformance8747"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8748"
  slug            = "zzconformance8749"
}

resource "netbox_power_outlet_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance8743"
}
