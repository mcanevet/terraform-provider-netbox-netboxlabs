resource "netbox_manufacturer" "dep_1" {
  name = "example-9867"
  slug = "example-9868"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-9869"
  slug            = "example-9870"
}

resource "netbox_module_bay_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-9864"
}
