resource "netbox_manufacturer" "dep_1" {
  name = "example-11946"
  slug = "example-11947"
}

resource "netbox_rack_type" "example" {
  form_factor     = "2-post-frame"
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-11948"
  slug            = "example-11949"
}
