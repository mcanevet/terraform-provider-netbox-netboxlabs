resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance12527"
  slug = "zzconformance12528"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance12529"
  slug            = "zzconformance12530"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance12532"
  slug = "zzconformance12533"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance12535"
  slug = "zzconformance12536"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_service" "subject" {
  name               = "zzconformance12524"
  parent_object_id   = netbox_device.dep_5.id
  parent_object_type = "dcim.device"
  port_mappings      = ["tcp/80"]
}
