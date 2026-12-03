resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8961"
  slug = "zzconformance8962"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8963"
  slug            = "zzconformance8964"
}

resource "netbox_inventory_item_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance8965"
}
