resource "netbox_manufacturer" "dep_1" {
  name = "example-2482"
  slug = "example-2483"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-2484"
  slug            = "example-2485"
}

resource "netbox_device_role" "dep_3" {
  name = "example-2487"
  slug = "example-2488"
}

resource "netbox_site" "dep_4" {
  name = "example-2490"
  slug = "example-2491"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_cooling_intake" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-2492"
}
