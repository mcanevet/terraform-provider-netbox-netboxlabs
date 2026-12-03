resource "netbox_manufacturer" "dep_1" {
  name = "example-12527"
  slug = "example-12528"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-12529"
  slug            = "example-12530"
}

resource "netbox_device_role" "dep_3" {
  name = "example-12532"
  slug = "example-12533"
}

resource "netbox_site" "dep_4" {
  name = "example-12535"
  slug = "example-12536"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_service" "example" {
  name               = "example-12524"
  parent_object_id   = netbox_device.dep_5.id
  parent_object_type = "dcim.device"
  port_mappings      = ["tcp/80"]
}
