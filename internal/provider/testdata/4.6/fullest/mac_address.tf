resource "netbox_owner_group" "dep_1" {
  name = "zzconformance7398"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance7396"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance7401"
  slug = "zzconformance7402"
}

resource "netbox_manufacturer" "dep_4" {
  name = "zzconformance7406"
  slug = "zzconformance7407"
}

resource "netbox_device_type" "dep_5" {
  manufacturer_id = netbox_manufacturer.dep_4.id
  model           = "zzconformance7408"
  slug            = "zzconformance7409"
}

resource "netbox_device_role" "dep_6" {
  name = "zzconformance7411"
  slug = "zzconformance7412"
}

resource "netbox_site" "dep_7" {
  name = "zzconformance7414"
  slug = "zzconformance7415"
}

resource "netbox_device" "dep_8" {
  device_type_id = netbox_device_type.dep_5.id
  role_id        = netbox_device_role.dep_6.id
  site_id        = netbox_site.dep_7.id
}

resource "netbox_device_interface" "dep_9" {
  device_id = netbox_device.dep_8.id
  name      = "zzconformance7416"
  type      = "virtual"
}

resource "netbox_mac_address" "subject" {
  assigned_object_id   = netbox_device_interface.dep_9.id
  assigned_object_type = "dcim.interface"
  comments             = "zzconformance7399"
  description          = "zzconformance7394"
  mac_address          = "aa:bb:00:1c:df:01"
  owner_id             = netbox_owner.dep_2.id
  tags                 = [netbox_tag.dep_3.name]
}
