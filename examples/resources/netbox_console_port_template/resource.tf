resource "netbox_manufacturer" "dep_1" {
  name = "example-1643"
  slug = "example-1644"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-1645"
  slug            = "example-1646"
}

resource "netbox_console_port_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-1640"
}
