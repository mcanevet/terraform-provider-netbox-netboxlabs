resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10572"
  slug = "zzconformance10573"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10574"
  slug            = "zzconformance10575"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance10577"
  slug = "zzconformance10578"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance10580"
  slug = "zzconformance10581"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_power_outlet" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance10582"
}
