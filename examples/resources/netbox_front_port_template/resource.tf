resource "netbox_manufacturer" "dep_1" {
  name = "example-4918"
  slug = "example-4919"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-4920"
  slug            = "example-4921"
}

resource "netbox_front_port_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-4914"
  type           = "8p8c"
}
