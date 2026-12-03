resource "netbox_manufacturer" "dep_1" {
  name = "example-15068"
  slug = "example-15069"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-15070"
  slug            = "example-15071"
}

resource "netbox_device_role" "dep_3" {
  name = "example-15073"
  slug = "example-15074"
}

resource "netbox_site" "dep_4" {
  name = "example-15076"
  slug = "example-15077"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "dep_6" {
  device_id = netbox_device.dep_5.id
  name      = "example-15078"
  type      = "ieee802.11a"
}

resource "netbox_manufacturer" "dep_7" {
  name = "example-15084"
  slug = "example-15085"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "example-15086"
  slug            = "example-15087"
}

resource "netbox_device_role" "dep_9" {
  name = "example-15089"
  slug = "example-15090"
}

resource "netbox_site" "dep_10" {
  name = "example-15092"
  slug = "example-15093"
}

resource "netbox_device" "dep_11" {
  device_type_id = netbox_device_type.dep_8.id
  role_id        = netbox_device_role.dep_9.id
  site_id        = netbox_site.dep_10.id
}

resource "netbox_device_interface" "dep_12" {
  device_id = netbox_device.dep_11.id
  name      = "example-15094"
  type      = "ieee802.11a"
}

resource "netbox_wireless_link" "example" {
  interface_a_id = netbox_device_interface.dep_6.id
  interface_b_id = netbox_device_interface.dep_12.id
}
