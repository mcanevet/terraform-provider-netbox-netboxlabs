resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7933"
  slug = "zzconformance7934"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7935"
  slug            = "zzconformance7936"
}

resource "netbox_module_bay_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance7930"
}
