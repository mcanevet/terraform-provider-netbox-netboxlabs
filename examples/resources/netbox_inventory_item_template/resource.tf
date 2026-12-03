resource "netbox_manufacturer" "dep_1" {
  name = "example-8961"
  slug = "example-8962"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-8963"
  slug            = "example-8964"
}

resource "netbox_inventory_item_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-8965"
}
