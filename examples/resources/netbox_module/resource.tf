resource "netbox_manufacturer" "dep_1" {
  name = "example-9501"
  slug = "example-9502"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-9503"
  slug            = "example-9504"
}

resource "netbox_device_role" "dep_3" {
  name = "example-9506"
  slug = "example-9507"
}

resource "netbox_site" "dep_4" {
  name = "example-9509"
  slug = "example-9510"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "example-9515"
  slug = "example-9516"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "example-9517"
  slug            = "example-9518"
}

resource "netbox_device_role" "dep_8" {
  name = "example-9520"
  slug = "example-9521"
}

resource "netbox_site" "dep_9" {
  name = "example-9523"
  slug = "example-9524"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_module_bay" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "example-9525"
}

resource "netbox_manufacturer" "dep_12" {
  name = "example-9528"
  slug = "example-9529"
}

resource "netbox_module_type" "dep_13" {
  manufacturer_id = netbox_manufacturer.dep_12.id
  model           = "example-9530"
}

resource "netbox_module" "example" {
  device_id      = netbox_device.dep_10.id
  module_bay_id  = netbox_module_bay.dep_11.id
  module_type_id = netbox_module_type.dep_13.id
}
