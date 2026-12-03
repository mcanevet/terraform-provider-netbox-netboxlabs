resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9718"
  slug = "zzconformance9719"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9720"
  slug            = "zzconformance9721"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance9723"
  slug = "zzconformance9724"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance9726"
  slug = "zzconformance9727"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_module_bay" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance9728"
}
