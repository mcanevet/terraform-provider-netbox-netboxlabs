resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance2660"
  slug = "zzconformance2661"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance2662"
  slug            = "zzconformance2663"
}

resource "netbox_cooling_intake_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance2657"
}
