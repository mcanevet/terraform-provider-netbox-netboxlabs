resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4769"
  slug = "zzconformance4770"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4771"
  slug            = "zzconformance4772"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance4774"
  slug = "zzconformance4775"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance4777"
  slug = "zzconformance4778"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_front_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance4779"
  type      = "8p8c"
}
