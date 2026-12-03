resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8818"
  slug = "zzconformance8819"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8820"
  slug            = "zzconformance8821"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance8823"
  slug = "zzconformance8824"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance8826"
  slug = "zzconformance8827"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_inventory_item" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance8828"
}
