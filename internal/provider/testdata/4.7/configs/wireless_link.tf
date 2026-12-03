resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance15068"
  slug = "zzconformance15069"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance15070"
  slug            = "zzconformance15071"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance15073"
  slug = "zzconformance15074"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance15076"
  slug = "zzconformance15077"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "dep_6" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance15078"
  type      = "ieee802.11a"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance15084"
  slug = "zzconformance15085"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "zzconformance15086"
  slug            = "zzconformance15087"
}

resource "netbox_device_role" "dep_9" {
  name = "zzconformance15089"
  slug = "zzconformance15090"
}

resource "netbox_site" "dep_10" {
  name = "zzconformance15092"
  slug = "zzconformance15093"
}

resource "netbox_device" "dep_11" {
  device_type_id = netbox_device_type.dep_8.id
  role_id        = netbox_device_role.dep_9.id
  site_id        = netbox_site.dep_10.id
}

resource "netbox_device_interface" "dep_12" {
  device_id = netbox_device.dep_11.id
  name      = "zzconformance15094"
  type      = "ieee802.11a"
}

resource "netbox_wireless_link" "subject" {
  interface_a_id = netbox_device_interface.dep_6.id
  interface_b_id = netbox_device_interface.dep_12.id
}
