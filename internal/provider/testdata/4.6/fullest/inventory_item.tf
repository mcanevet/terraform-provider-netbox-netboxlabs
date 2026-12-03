resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance6914"
  slug = "zzconformance6915"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance6916"
  slug            = "zzconformance6917"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance6919"
  slug = "zzconformance6920"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance6922"
  slug = "zzconformance6923"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance6928"
  slug = "zzconformance6929"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance6930"
  slug            = "zzconformance6931"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance6933"
  slug = "zzconformance6934"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance6936"
  slug = "zzconformance6937"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_inventory_item" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "zzconformance6938"
}

resource "netbox_inventory_item_role" "dep_12" {
  name = "zzconformance6943"
  slug = "zzconformance6944"
}

resource "netbox_manufacturer" "dep_13" {
  name = "zzconformance6946"
  slug = "zzconformance6947"
}

resource "netbox_owner_group" "dep_14" {
  name = "zzconformance6956"
}

resource "netbox_owner" "dep_15" {
  group_id = netbox_owner_group.dep_14.id
  name     = "zzconformance6954"
}

resource "netbox_tag" "dep_16" {
  name = "zzconformance6958"
  slug = "zzconformance6959"
}

resource "netbox_inventory_item" "subject" {
  asset_tag       = "zzconformance6950"
  description     = "zzconformance6952"
  device_id       = netbox_device.dep_10.id
  discovered      = false
  label           = "zzconformance6940"
  manufacturer_id = netbox_manufacturer.dep_13.id
  name            = "zzconformance6939"
  owner_id        = netbox_owner.dep_15.id
  parent_id       = netbox_inventory_item.dep_11.id
  part_id         = "zzconformance6948"
  role_id         = netbox_inventory_item_role.dep_12.id
  serial          = "zzconformance6949"
  status          = "offline"
  tags            = [netbox_tag.dep_16.name]
}
