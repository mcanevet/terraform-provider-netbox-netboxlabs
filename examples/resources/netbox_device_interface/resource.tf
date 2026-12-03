resource "netbox_manufacturer" "dep_1" {
  name = "example-7662"
  slug = "example-7663"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-7664"
  slug            = "example-7665"
}

resource "netbox_device_role" "dep_3" {
  name = "example-7667"
  slug = "example-7668"
}

resource "netbox_site" "dep_4" {
  name = "example-7670"
  slug = "example-7671"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-7672"
  type      = "virtual"
}
