resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1502"
  slug = "zzconformance1503"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1504"
  slug            = "zzconformance1505"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance1507"
  slug = "zzconformance1508"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1510"
  slug = "zzconformance1511"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance1516"
  slug = "zzconformance1517"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance1518"
  slug            = "zzconformance1519"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance1521"
  slug = "zzconformance1522"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance1524"
  slug = "zzconformance1525"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance1530"
  slug = "zzconformance1531"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance1532"
  slug            = "zzconformance1533"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance1535"
  slug = "zzconformance1536"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance1538"
  slug = "zzconformance1539"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance1540"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance1543"
  slug = "zzconformance1544"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance1545"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance1555"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance1553"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance1557"
  slug = "zzconformance1558"
}

resource "netbox_console_port" "subject" {
  description    = "zzconformance1550"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance1547"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance1546"
  owner_id       = netbox_owner.dep_21.id
  speed          = 1200
  tags           = [netbox_tag.dep_22.name]
  type           = "de-9"
}
