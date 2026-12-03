resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3020"
  slug = "zzconformance3021"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3022"
  slug            = "zzconformance3023"
}

resource "netbox_cooling_outflow_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance3017"
}
