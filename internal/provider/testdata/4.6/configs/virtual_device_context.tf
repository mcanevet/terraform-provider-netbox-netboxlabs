resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance12245"
  slug = "zzconformance12246"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance12247"
  slug            = "zzconformance12248"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance12250"
  slug = "zzconformance12251"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance12253"
  slug = "zzconformance12254"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_virtual_device_context" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance12241"
  status    = "active"
}
