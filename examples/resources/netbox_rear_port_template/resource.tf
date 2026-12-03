resource "netbox_manufacturer" "dep_1" {
  name = "example-12270"
  slug = "example-12271"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-12272"
  slug            = "example-12273"
}

resource "netbox_rear_port_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-12266"
  type           = "8p8c"
}
