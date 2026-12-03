resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9867"
  slug = "zzconformance9868"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9869"
  slug            = "zzconformance9870"
}

resource "netbox_module_bay_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance9864"
}
