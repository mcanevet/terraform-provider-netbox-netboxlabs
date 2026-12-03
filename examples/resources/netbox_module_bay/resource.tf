resource "netbox_manufacturer" "dep_1" {
  name = "example-9718"
  slug = "example-9719"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-9720"
  slug            = "example-9721"
}

resource "netbox_device_role" "dep_3" {
  name = "example-9723"
  slug = "example-9724"
}

resource "netbox_site" "dep_4" {
  name = "example-9726"
  slug = "example-9727"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_module_bay" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-9728"
}
