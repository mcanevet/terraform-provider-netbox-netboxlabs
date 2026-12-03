resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1519"
  slug = "zzconformance1520"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1521"
  slug            = "zzconformance1522"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance1524"
  slug = "zzconformance1525"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1527"
  slug = "zzconformance1528"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance1533"
  slug = "zzconformance1534"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance1535"
  slug            = "zzconformance1536"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance1538"
  slug = "zzconformance1539"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance1541"
  slug = "zzconformance1542"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance1547"
  slug = "zzconformance1548"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance1549"
  slug            = "zzconformance1550"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance1552"
  slug = "zzconformance1553"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance1555"
  slug = "zzconformance1556"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance1557"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance1560"
  slug = "zzconformance1561"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance1562"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance1572"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance1570"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance1574"
  slug = "zzconformance1575"
}

resource "netbox_console_port" "subject" {
  description    = "zzconformance1567"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance1564"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance1563"
  owner_id       = netbox_owner.dep_21.id
  speed          = 1200
  tags           = [netbox_tag.dep_22.name]
  type           = "de-9"
}
