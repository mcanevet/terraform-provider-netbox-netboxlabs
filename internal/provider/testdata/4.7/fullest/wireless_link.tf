resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance15100"
  slug = "zzconformance15101"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance15102"
  slug            = "zzconformance15103"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance15105"
  slug = "zzconformance15106"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance15108"
  slug = "zzconformance15109"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "dep_6" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance15110"
  type      = "ieee802.11a"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance15116"
  slug = "zzconformance15117"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "zzconformance15118"
  slug            = "zzconformance15119"
}

resource "netbox_device_role" "dep_9" {
  name = "zzconformance15121"
  slug = "zzconformance15122"
}

resource "netbox_site" "dep_10" {
  name = "zzconformance15124"
  slug = "zzconformance15125"
}

resource "netbox_device" "dep_11" {
  device_type_id = netbox_device_type.dep_8.id
  role_id        = netbox_device_role.dep_9.id
  site_id        = netbox_site.dep_10.id
}

resource "netbox_device_interface" "dep_12" {
  device_id = netbox_device.dep_11.id
  name      = "zzconformance15126"
  type      = "ieee802.11a"
}

resource "netbox_tenant" "dep_13" {
  name = "zzconformance15131"
  slug = "zzconformance15132"
}

resource "netbox_owner_group" "dep_14" {
  name = "zzconformance15142"
}

resource "netbox_owner" "dep_15" {
  group_id = netbox_owner_group.dep_14.id
  name     = "zzconformance15140"
}

resource "netbox_tag" "dep_16" {
  name = "zzconformance15145"
  slug = "zzconformance15146"
}

resource "netbox_wireless_link" "subject" {
  auth_cipher    = "auto"
  auth_psk       = "zzconformance15135"
  auth_type      = "open"
  comments       = "zzconformance15143"
  description    = "zzconformance15138"
  distance       = 1.0
  distance_unit  = "km"
  interface_a_id = netbox_device_interface.dep_6.id
  interface_b_id = netbox_device_interface.dep_12.id
  owner_id       = netbox_owner.dep_15.id
  ssid           = "zzconformance15128"
  status         = "connected"
  tags           = [netbox_tag.dep_16.name]
  tenant_id      = netbox_tenant.dep_13.id
}
