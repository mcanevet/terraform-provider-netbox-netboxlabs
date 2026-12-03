resource "netbox_manufacturer" "dep_1" {
  name = "example-4015"
  slug = "example-4016"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-4017"
  slug            = "example-4018"
}

resource "netbox_device_role" "dep_3" {
  name = "example-4020"
  slug = "example-4021"
}

resource "netbox_site" "dep_4" {
  name = "example-4023"
  slug = "example-4024"
}

resource "netbox_device" "example" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}
