resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7939"
  slug = "zzconformance7940"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7941"
  slug            = "zzconformance7942"
}

resource "netbox_module_bay_template" "subject" {
  description    = "zzconformance7947"
  device_type_id = netbox_device_type.dep_2.id
  enabled        = false
  label          = "zzconformance7944"
  name           = "zzconformance7943"
  position       = "zzconformance7945"
}
