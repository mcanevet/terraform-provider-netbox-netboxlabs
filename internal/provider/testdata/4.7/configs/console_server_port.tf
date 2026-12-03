resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1795"
  slug = "zzconformance1796"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1797"
  slug            = "zzconformance1798"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance1800"
  slug = "zzconformance1801"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1803"
  slug = "zzconformance1804"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_console_server_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance1805"
}
