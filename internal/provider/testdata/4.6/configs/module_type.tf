resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7994"
  slug = "zzconformance7995"
}

resource "netbox_module_type" "subject" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7996"
}
