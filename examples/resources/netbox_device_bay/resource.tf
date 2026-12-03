resource "netbox_manufacturer" "dep_1" {
  name = "example-4195"
  slug = "example-4196"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-4197"
  slug            = "example-4198"
  subdevice_role  = "parent"
}

resource "netbox_device_role" "dep_3" {
  name = "example-4200"
  slug = "example-4201"
}

resource "netbox_site" "dep_4" {
  name = "example-4203"
  slug = "example-4204"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_bay" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-4205"
}
