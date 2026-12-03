resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance2846"
  slug = "zzconformance2847"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance2848"
  slug            = "zzconformance2849"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance2851"
  slug = "zzconformance2852"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance2854"
  slug = "zzconformance2855"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_cooling_outflow" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance2856"
}
