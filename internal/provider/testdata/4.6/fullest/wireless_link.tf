resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance13151"
  slug = "zzconformance13152"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance13153"
  slug            = "zzconformance13154"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance13156"
  slug = "zzconformance13157"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance13159"
  slug = "zzconformance13160"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "dep_6" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance13161"
  type      = "ieee802.11a"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance13167"
  slug = "zzconformance13168"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "zzconformance13169"
  slug            = "zzconformance13170"
}

resource "netbox_device_role" "dep_9" {
  name = "zzconformance13172"
  slug = "zzconformance13173"
}

resource "netbox_site" "dep_10" {
  name = "zzconformance13175"
  slug = "zzconformance13176"
}

resource "netbox_device" "dep_11" {
  device_type_id = netbox_device_type.dep_8.id
  role_id        = netbox_device_role.dep_9.id
  site_id        = netbox_site.dep_10.id
}

resource "netbox_device_interface" "dep_12" {
  device_id = netbox_device.dep_11.id
  name      = "zzconformance13177"
  type      = "ieee802.11a"
}

resource "netbox_tenant" "dep_13" {
  name = "zzconformance13182"
  slug = "zzconformance13183"
}

resource "netbox_owner_group" "dep_14" {
  name = "zzconformance13193"
}

resource "netbox_owner" "dep_15" {
  group_id = netbox_owner_group.dep_14.id
  name     = "zzconformance13191"
}

resource "netbox_tag" "dep_16" {
  name = "zzconformance13196"
  slug = "zzconformance13197"
}

resource "netbox_wireless_link" "subject" {
  auth_cipher    = "auto"
  auth_psk       = "zzconformance13186"
  auth_type      = "open"
  comments       = "zzconformance13194"
  description    = "zzconformance13189"
  distance       = 1.0
  distance_unit  = "km"
  interface_a_id = netbox_device_interface.dep_6.id
  interface_b_id = netbox_device_interface.dep_12.id
  owner_id       = netbox_owner.dep_15.id
  ssid           = "zzconformance13179"
  status         = "connected"
  tags           = [netbox_tag.dep_16.name]
  tenant_id      = netbox_tenant.dep_13.id
}
