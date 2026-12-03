resource "netbox_manufacturer" "dep_1" {
  name = "example-4389"
  slug = "example-4390"
}

resource "netbox_device_type" "example" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-4391"
  slug            = "example-4392"
}
