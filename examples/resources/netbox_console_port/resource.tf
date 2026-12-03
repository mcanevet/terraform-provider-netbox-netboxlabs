resource "netbox_manufacturer" "dep_1" {
  name = "example-1505"
  slug = "example-1506"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-1507"
  slug            = "example-1508"
}

resource "netbox_device_role" "dep_3" {
  name = "example-1510"
  slug = "example-1511"
}

resource "netbox_site" "dep_4" {
  name = "example-1513"
  slug = "example-1514"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_console_port" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-1515"
}
