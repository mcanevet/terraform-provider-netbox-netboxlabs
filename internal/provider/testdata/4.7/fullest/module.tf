resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9534"
  slug = "zzconformance9535"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9536"
  slug            = "zzconformance9537"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance9539"
  slug = "zzconformance9540"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance9542"
  slug = "zzconformance9543"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance9548"
  slug = "zzconformance9549"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance9550"
  slug            = "zzconformance9551"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance9553"
  slug = "zzconformance9554"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance9556"
  slug = "zzconformance9557"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_module_bay" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "zzconformance9558"
}

resource "netbox_manufacturer" "dep_12" {
  name = "zzconformance9561"
  slug = "zzconformance9562"
}

resource "netbox_module_type" "dep_13" {
  manufacturer_id = netbox_manufacturer.dep_12.id
  model           = "zzconformance9563"
}

resource "netbox_owner_group" "dep_14" {
  name = "zzconformance9571"
}

resource "netbox_owner" "dep_15" {
  group_id = netbox_owner_group.dep_14.id
  name     = "zzconformance9569"
}

resource "netbox_tag" "dep_16" {
  name = "zzconformance9574"
  slug = "zzconformance9575"
}

resource "netbox_module" "subject" {
  asset_tag      = "zzconformance9566"
  comments       = "zzconformance9572"
  description    = "zzconformance9567"
  device_id      = netbox_device.dep_10.id
  module_bay_id  = netbox_module_bay.dep_11.id
  module_type_id = netbox_module_type.dep_13.id
  owner_id       = netbox_owner.dep_15.id
  serial         = "zzconformance9565"
  status         = "offline"
  tags           = [netbox_tag.dep_16.name]
}
