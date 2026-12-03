resource "netbox_manufacturer" "dep_1" {
  name = "example-10572"
  slug = "example-10573"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-10574"
  slug            = "example-10575"
}

resource "netbox_device_role" "dep_3" {
  name = "example-10577"
  slug = "example-10578"
}

resource "netbox_site" "dep_4" {
  name = "example-10580"
  slug = "example-10581"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_power_outlet" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-10582"
}
