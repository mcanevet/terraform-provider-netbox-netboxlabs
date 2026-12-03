resource "netbox_owner_group" "dep_1" {
  name = "zzconformance9316"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance9314"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance9319"
  slug = "zzconformance9320"
}

resource "netbox_manufacturer" "dep_4" {
  name = "zzconformance9324"
  slug = "zzconformance9325"
}

resource "netbox_device_type" "dep_5" {
  manufacturer_id = netbox_manufacturer.dep_4.id
  model           = "zzconformance9326"
  slug            = "zzconformance9327"
}

resource "netbox_device_role" "dep_6" {
  name = "zzconformance9329"
  slug = "zzconformance9330"
}

resource "netbox_site" "dep_7" {
  name = "zzconformance9332"
  slug = "zzconformance9333"
}

resource "netbox_device" "dep_8" {
  device_type_id = netbox_device_type.dep_5.id
  role_id        = netbox_device_role.dep_6.id
  site_id        = netbox_site.dep_7.id
}

resource "netbox_device_interface" "dep_9" {
  device_id = netbox_device.dep_8.id
  name      = "zzconformance9334"
  type      = "virtual"
}

resource "netbox_mac_address" "subject" {
  assigned_object_id   = netbox_device_interface.dep_9.id
  assigned_object_type = "dcim.interface"
  comments             = "zzconformance9317"
  description          = "zzconformance9312"
  mac_address          = "aa:bb:00:24:5d:01"
  owner_id             = netbox_owner.dep_2.id
  tags                 = [netbox_tag.dep_3.name]
}
