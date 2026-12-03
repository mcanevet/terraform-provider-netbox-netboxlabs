resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8968"
  slug = "zzconformance8969"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8970"
  slug            = "zzconformance8971"
}

resource "netbox_manufacturer" "dep_3" {
  name = "zzconformance8975"
  slug = "zzconformance8976"
}

resource "netbox_device_type" "dep_4" {
  manufacturer_id = netbox_manufacturer.dep_3.id
  model           = "zzconformance8977"
  slug            = "zzconformance8978"
}

resource "netbox_inventory_item_template" "dep_5" {
  device_type_id = netbox_device_type.dep_4.id
  name           = "zzconformance8979"
}

resource "netbox_inventory_item_role" "dep_6" {
  name = "zzconformance8983"
  slug = "zzconformance8984"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance8986"
  slug = "zzconformance8987"
}

resource "netbox_manufacturer" "dep_8" {
  name = "zzconformance8995"
  slug = "zzconformance8996"
}

resource "netbox_device_type" "dep_9" {
  manufacturer_id = netbox_manufacturer.dep_8.id
  model           = "zzconformance8997"
  slug            = "zzconformance8998"
}

resource "netbox_console_port_template" "dep_10" {
  device_type_id = netbox_device_type.dep_9.id
  name           = "zzconformance8992"
}

resource "netbox_inventory_item_template" "subject" {
  component_id    = netbox_console_port_template.dep_10.id
  component_type  = "dcim.consoleporttemplate"
  description     = "zzconformance8989"
  device_type_id  = netbox_device_type.dep_2.id
  label           = "zzconformance8981"
  manufacturer_id = netbox_manufacturer.dep_7.id
  name            = "zzconformance8980"
  parent_id       = netbox_inventory_item_template.dep_5.id
  part_id         = "zzconformance8988"
  role_id         = netbox_inventory_item_role.dep_6.id
}
