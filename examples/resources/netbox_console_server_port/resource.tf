resource "netbox_manufacturer" "dep_1" {
  name = "example-1795"
  slug = "example-1796"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-1797"
  slug            = "example-1798"
}

resource "netbox_device_role" "dep_3" {
  name = "example-1800"
  slug = "example-1801"
}

resource "netbox_site" "dep_4" {
  name = "example-1803"
  slug = "example-1804"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_console_server_port" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-1805"
}
