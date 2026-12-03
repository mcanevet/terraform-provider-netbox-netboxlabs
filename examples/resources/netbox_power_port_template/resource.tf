resource "netbox_manufacturer" "dep_1" {
  name = "example-11192"
  slug = "example-11193"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-11194"
  slug            = "example-11195"
}

resource "netbox_power_port_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-11189"
}
