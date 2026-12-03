resource "netbox_manufacturer" "dep_1" {
  name = "example-9991"
  slug = "example-9992"
}

resource "netbox_module_type" "example" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-9993"
}
