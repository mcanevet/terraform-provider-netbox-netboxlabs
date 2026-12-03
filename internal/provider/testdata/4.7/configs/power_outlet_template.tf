resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10748"
  slug = "zzconformance10749"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10750"
  slug            = "zzconformance10751"
}

resource "netbox_power_outlet_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance10745"
}
