resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance1809"
  slug = "zzconformance1810"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance1811"
  slug            = "zzconformance1812"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance1814"
  slug = "zzconformance1815"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1817"
  slug = "zzconformance1818"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance1823"
  slug = "zzconformance1824"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance1825"
  slug            = "zzconformance1826"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance1828"
  slug = "zzconformance1829"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance1831"
  slug = "zzconformance1832"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance1837"
  slug = "zzconformance1838"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance1839"
  slug            = "zzconformance1840"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance1842"
  slug = "zzconformance1843"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance1845"
  slug = "zzconformance1846"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance1847"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance1850"
  slug = "zzconformance1851"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance1852"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_owner_group" "dep_20" {
  name = "zzconformance1862"
}

resource "netbox_owner" "dep_21" {
  group_id = netbox_owner_group.dep_20.id
  name     = "zzconformance1860"
}

resource "netbox_tag" "dep_22" {
  name = "zzconformance1864"
  slug = "zzconformance1865"
}

resource "netbox_console_server_port" "subject" {
  description    = "zzconformance1857"
  device_id      = netbox_device.dep_5.id
  label          = "zzconformance1854"
  mark_connected = false
  module_id      = netbox_module.dep_19.id
  name           = "zzconformance1853"
  owner_id       = netbox_owner.dep_21.id
  speed          = 1200
  tags           = [netbox_tag.dep_22.name]
  type           = "de-9"
}
