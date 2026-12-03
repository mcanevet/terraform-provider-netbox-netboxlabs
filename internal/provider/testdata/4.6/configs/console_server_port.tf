resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1778"
  slug = "zzconformance1779"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1780"
  slug            = "zzconformance1781"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance1783"
  slug = "zzconformance1784"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1786"
  slug = "zzconformance1787"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_console_server_port" "subject" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance1788"
}
