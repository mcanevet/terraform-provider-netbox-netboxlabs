resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9991"
  slug = "zzconformance9992"
}

resource "netbox_module_type" "subject" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9993"
}
