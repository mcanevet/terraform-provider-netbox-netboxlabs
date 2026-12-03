resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8832"
  slug = "zzconformance8833"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8834"
  slug            = "zzconformance8835"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance8837"
  slug = "zzconformance8838"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance8840"
  slug = "zzconformance8841"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance8846"
  slug = "zzconformance8847"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance8848"
  slug            = "zzconformance8849"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance8851"
  slug = "zzconformance8852"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance8854"
  slug = "zzconformance8855"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_inventory_item" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "zzconformance8856"
}

resource "netbox_inventory_item_role" "dep_12" {
  name = "zzconformance8861"
  slug = "zzconformance8862"
}

resource "netbox_manufacturer" "dep_13" {
  name = "zzconformance8864"
  slug = "zzconformance8865"
}

resource "netbox_owner_group" "dep_14" {
  name = "zzconformance8874"
}

resource "netbox_owner" "dep_15" {
  group_id = netbox_owner_group.dep_14.id
  name     = "zzconformance8872"
}

resource "netbox_tag" "dep_16" {
  name = "zzconformance8876"
  slug = "zzconformance8877"
}

resource "netbox_inventory_item" "subject" {
  asset_tag       = "zzconformance8868"
  description     = "zzconformance8870"
  device_id       = netbox_device.dep_10.id
  discovered      = false
  label           = "zzconformance8858"
  manufacturer_id = netbox_manufacturer.dep_13.id
  name            = "zzconformance8857"
  owner_id        = netbox_owner.dep_15.id
  parent_id       = netbox_inventory_item.dep_11.id
  part_id         = "zzconformance8866"
  role_id         = netbox_inventory_item_role.dep_12.id
  serial          = "zzconformance8867"
  status          = "offline"
  tags            = [netbox_tag.dep_16.name]
}
