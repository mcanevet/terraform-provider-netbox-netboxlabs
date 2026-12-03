resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance2993"
  slug = "zzconformance2994"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance2995"
  slug            = "zzconformance2996"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance2998"
  slug = "zzconformance2999"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance3001"
  slug = "zzconformance3002"
}

resource "netbox_device" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}
