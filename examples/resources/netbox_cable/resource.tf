resource "netbox_manufacturer" "dep_1" {
  name = "example-0362"
  slug = "example-0363"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-0364"
  slug            = "example-0365"
}

resource "netbox_device_role" "dep_3" {
  name = "example-0367"
  slug = "example-0368"
}

resource "netbox_site" "dep_4" {
  name = "example-0370"
  slug = "example-0371"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "dep_6" {
  device_id = netbox_device.dep_5.id
  name      = "example-0372"
  type      = "1000base-t"
}

resource "netbox_manufacturer" "dep_7" {
  name = "example-0377"
  slug = "example-0378"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "example-0379"
  slug            = "example-0380"
}

resource "netbox_device_role" "dep_9" {
  name = "example-0382"
  slug = "example-0383"
}

resource "netbox_site" "dep_10" {
  name = "example-0385"
  slug = "example-0386"
}

resource "netbox_device" "dep_11" {
  device_type_id = netbox_device_type.dep_8.id
  role_id        = netbox_device_role.dep_9.id
  site_id        = netbox_site.dep_10.id
}

resource "netbox_device_interface" "dep_12" {
  device_id = netbox_device.dep_11.id
  name      = "example-0387"
  type      = "1000base-t"
}

resource "netbox_cable" "example" {
  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.dep_6.id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.dep_12.id
  }]
}
