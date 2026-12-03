resource "netbox_manufacturer" "dep_1" {
  name = "example-2660"
  slug = "example-2661"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-2662"
  slug            = "example-2663"
}

resource "netbox_cooling_intake_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-2657"
}
