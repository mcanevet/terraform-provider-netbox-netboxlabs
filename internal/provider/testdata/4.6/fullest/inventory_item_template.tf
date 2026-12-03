resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7050"
  slug = "zzconformance7051"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7052"
  slug            = "zzconformance7053"
}

resource "netbox_manufacturer" "dep_3" {
  name = "zzconformance7057"
  slug = "zzconformance7058"
}

resource "netbox_device_type" "dep_4" {
  manufacturer_id = netbox_manufacturer.dep_3.id
  model           = "zzconformance7059"
  slug            = "zzconformance7060"
}

resource "netbox_inventory_item_template" "dep_5" {
  device_type_id = netbox_device_type.dep_4.id
  name           = "zzconformance7061"
}

resource "netbox_inventory_item_role" "dep_6" {
  name = "zzconformance7065"
  slug = "zzconformance7066"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance7068"
  slug = "zzconformance7069"
}

resource "netbox_manufacturer" "dep_8" {
  name = "zzconformance7077"
  slug = "zzconformance7078"
}

resource "netbox_device_type" "dep_9" {
  manufacturer_id = netbox_manufacturer.dep_8.id
  model           = "zzconformance7079"
  slug            = "zzconformance7080"
}

resource "netbox_console_port_template" "dep_10" {
  device_type_id = netbox_device_type.dep_9.id
  name           = "zzconformance7074"
}

resource "netbox_inventory_item_template" "subject" {
  component_id    = netbox_console_port_template.dep_10.id
  component_type  = "dcim.consoleporttemplate"
  description     = "zzconformance7071"
  device_type_id  = netbox_device_type.dep_2.id
  label           = "zzconformance7063"
  manufacturer_id = netbox_manufacturer.dep_7.id
  name            = "zzconformance7062"
  parent_id       = netbox_inventory_item_template.dep_5.id
  part_id         = "zzconformance7070"
  role_id         = netbox_inventory_item_role.dep_6.id
}
