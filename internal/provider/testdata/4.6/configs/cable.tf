resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance0362"
  slug = "zzconformance0363"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance0364"
  slug            = "zzconformance0365"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance0367"
  slug = "zzconformance0368"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance0370"
  slug = "zzconformance0371"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "dep_6" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance0372"
  type      = "1000base-t"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance0377"
  slug = "zzconformance0378"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "zzconformance0379"
  slug            = "zzconformance0380"
}

resource "netbox_device_role" "dep_9" {
  name = "zzconformance0382"
  slug = "zzconformance0383"
}

resource "netbox_site" "dep_10" {
  name = "zzconformance0385"
  slug = "zzconformance0386"
}

resource "netbox_device" "dep_11" {
  device_type_id = netbox_device_type.dep_8.id
  role_id        = netbox_device_role.dep_9.id
  site_id        = netbox_site.dep_10.id
}

resource "netbox_device_interface" "dep_12" {
  device_id = netbox_device.dep_11.id
  name      = "zzconformance0387"
  type      = "1000base-t"
}

resource "netbox_cable" "subject" {
  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.dep_6.id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.dep_12.id
  }]
}
