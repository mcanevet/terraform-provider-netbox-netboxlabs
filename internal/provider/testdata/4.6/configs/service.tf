resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10519"
  slug = "zzconformance10520"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10521"
  slug            = "zzconformance10522"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance10524"
  slug = "zzconformance10525"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance10527"
  slug = "zzconformance10528"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_service" "subject" {
  name               = "zzconformance10514"
  parent_object_id   = netbox_device.dep_5.id
  parent_object_type = "dcim.device"
  ports              = [1]
  protocol           = "tcp"
}
