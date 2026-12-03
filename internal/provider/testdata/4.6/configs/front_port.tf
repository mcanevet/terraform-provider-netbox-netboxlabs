resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3759"
  slug = "zzconformance3760"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3761"
  slug            = "zzconformance3762"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance3764"
  slug = "zzconformance3765"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance3767"
  slug = "zzconformance3768"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_front_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance3769"
  type      = "8p8c"
}
