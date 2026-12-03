resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9036"
  slug = "zzconformance9037"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9038"
  slug            = "zzconformance9039"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance9041"
  slug = "zzconformance9042"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance9044"
  slug = "zzconformance9045"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_power_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance9046"
}
