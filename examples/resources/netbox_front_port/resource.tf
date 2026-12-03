resource "netbox_manufacturer" "dep_1" {
  name = "example-4769"
  slug = "example-4770"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-4771"
  slug            = "example-4772"
}

resource "netbox_device_role" "dep_3" {
  name = "example-4774"
  slug = "example-4775"
}

resource "netbox_site" "dep_4" {
  name = "example-4777"
  slug = "example-4778"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_front_port" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-4779"
  type      = "8p8c"
}
