resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance13119"
  slug = "zzconformance13120"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance13121"
  slug            = "zzconformance13122"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance13124"
  slug = "zzconformance13125"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance13127"
  slug = "zzconformance13128"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "dep_6" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance13129"
  type      = "ieee802.11a"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance13135"
  slug = "zzconformance13136"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "zzconformance13137"
  slug            = "zzconformance13138"
}

resource "netbox_device_role" "dep_9" {
  name = "zzconformance13140"
  slug = "zzconformance13141"
}

resource "netbox_site" "dep_10" {
  name = "zzconformance13143"
  slug = "zzconformance13144"
}

resource "netbox_device" "dep_11" {
  device_type_id = netbox_device_type.dep_8.id
  role_id        = netbox_device_role.dep_9.id
  site_id        = netbox_site.dep_10.id
}

resource "netbox_device_interface" "dep_12" {
  device_id = netbox_device.dep_11.id
  name      = "zzconformance13145"
  type      = "ieee802.11a"
}

resource "netbox_wireless_link" "subject" {
  interface_a_id = netbox_device_interface.dep_6.id
  interface_b_id = netbox_device_interface.dep_12.id
}
