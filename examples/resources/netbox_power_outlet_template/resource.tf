resource "netbox_manufacturer" "dep_1" {
  name = "example-10748"
  slug = "example-10749"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-10750"
  slug            = "example-10751"
}

resource "netbox_power_outlet_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-10745"
}
