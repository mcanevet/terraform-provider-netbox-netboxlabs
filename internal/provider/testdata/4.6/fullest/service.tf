resource "netbox_ip_address" "dep_1" {
  address = "10.41.39.1/24"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance10540"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance10538"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance10543"
  slug = "zzconformance10544"
}

resource "netbox_manufacturer" "dep_5" {
  name = "zzconformance10547"
  slug = "zzconformance10548"
}

resource "netbox_device_type" "dep_6" {
  manufacturer_id = netbox_manufacturer.dep_5.id
  model           = "zzconformance10549"
  slug            = "zzconformance10550"
}

resource "netbox_device_role" "dep_7" {
  name = "zzconformance10552"
  slug = "zzconformance10553"
}

resource "netbox_site" "dep_8" {
  name = "zzconformance10555"
  slug = "zzconformance10556"
}

resource "netbox_device" "dep_9" {
  device_type_id = netbox_device_type.dep_6.id
  role_id        = netbox_device_role.dep_7.id
  site_id        = netbox_site.dep_8.id
}

resource "netbox_service" "subject" {
  comments           = "zzconformance10541"
  description        = "zzconformance10536"
  ipaddress_ids      = [netbox_ip_address.dep_1.id]
  name               = "zzconformance10531"
  owner_id           = netbox_owner.dep_3.id
  parent_object_id   = netbox_device.dep_9.id
  parent_object_type = "dcim.device"
  ports              = [1]
  protocol           = "tcp"
  tags               = [netbox_tag.dep_4.name]
}
