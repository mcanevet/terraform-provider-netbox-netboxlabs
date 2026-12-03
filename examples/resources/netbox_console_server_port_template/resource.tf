resource "netbox_manufacturer" "dep_1" {
  name = "example-1933"
  slug = "example-1934"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-1935"
  slug            = "example-1936"
}

resource "netbox_console_server_port_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-1930"
}
