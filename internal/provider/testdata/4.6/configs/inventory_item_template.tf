resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7043"
  slug = "zzconformance7044"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7045"
  slug            = "zzconformance7046"
}

resource "netbox_inventory_item_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance7047"
}
