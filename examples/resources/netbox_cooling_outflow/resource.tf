resource "netbox_manufacturer" "dep_1" {
  name = "example-2846"
  slug = "example-2847"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-2848"
  slug            = "example-2849"
}

resource "netbox_device_role" "dep_3" {
  name = "example-2851"
  slug = "example-2852"
}

resource "netbox_site" "dep_4" {
  name = "example-2854"
  slug = "example-2855"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_cooling_outflow" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-2856"
}
