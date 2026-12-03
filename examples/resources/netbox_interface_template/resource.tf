resource "netbox_manufacturer" "dep_1" {
  name = "example-8130"
  slug = "example-8131"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-8132"
  slug            = "example-8133"
}

resource "netbox_interface_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-8126"
  type           = "virtual"
}
