resource "netbox_manufacturer" "dep_1" {
  name = "example-12121"
  slug = "example-12122"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-12123"
  slug            = "example-12124"
}

resource "netbox_device_role" "dep_3" {
  name = "example-12126"
  slug = "example-12127"
}

resource "netbox_site" "dep_4" {
  name = "example-12129"
  slug = "example-12130"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_rear_port" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-12131"
  type      = "8p8c"
}
