resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1792"
  slug = "zzconformance1793"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1794"
  slug            = "zzconformance1795"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance1797"
  slug = "zzconformance1798"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1800"
  slug = "zzconformance1801"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance1806"
  slug = "zzconformance1807"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance1808"
  slug            = "zzconformance1809"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance1811"
  slug = "zzconformance1812"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance1814"
  slug = "zzconformance1815"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance1820"
  slug = "zzconformance1821"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance1822"
  slug            = "zzconformance1823"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance1825"
  slug = "zzconformance1826"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance1828"
  slug = "zzconformance1829"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance1830"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance1833"
  slug = "zzconformance1834"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance1835"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance1845"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance1843"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance1847"
  slug = "zzconformance1848"
}

resource "netbox_console_server_port" "subject" {
  description    = "zzconformance1840"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance1837"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance1836"
  owner_id       = netbox_owner.dep_21.id
  speed          = 1200
  tags           = [netbox_tag.dep_22.name]
  type           = "de-9"
}
