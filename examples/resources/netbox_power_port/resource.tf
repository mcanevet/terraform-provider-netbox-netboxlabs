resource "netbox_manufacturer" "dep_1" {
  name = "example-11038"
  slug = "example-11039"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-11040"
  slug            = "example-11041"
}

resource "netbox_device_role" "dep_3" {
  name = "example-11043"
  slug = "example-11044"
}

resource "netbox_site" "dep_4" {
  name = "example-11046"
  slug = "example-11047"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_power_port" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-11048"
}
