resource "netbox_manufacturer" "dep_1" {
  name = "example-14273"
  slug = "example-14274"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-14275"
  slug            = "example-14276"
}

resource "netbox_device_role" "dep_3" {
  name = "example-14278"
  slug = "example-14279"
}

resource "netbox_site" "dep_4" {
  name = "example-14281"
  slug = "example-14282"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_virtual_device_context" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-14269"
  status    = "active"
}
