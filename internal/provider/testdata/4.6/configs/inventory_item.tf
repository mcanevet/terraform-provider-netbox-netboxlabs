resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance6900"
  slug = "zzconformance6901"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance6902"
  slug            = "zzconformance6903"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance6905"
  slug = "zzconformance6906"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance6908"
  slug = "zzconformance6909"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_inventory_item" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance6910"
}
