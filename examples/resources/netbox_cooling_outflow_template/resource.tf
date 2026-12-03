resource "netbox_manufacturer" "dep_1" {
  name = "example-3020"
  slug = "example-3021"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-3022"
  slug            = "example-3023"
}

resource "netbox_cooling_outflow_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-3017"
}
