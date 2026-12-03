resource "netbox_manufacturer" "dep_1" {
  name = "example-8818"
  slug = "example-8819"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-8820"
  slug            = "example-8821"
}

resource "netbox_device_role" "dep_3" {
  name = "example-8823"
  slug = "example-8824"
}

resource "netbox_site" "dep_4" {
  name = "example-8826"
  slug = "example-8827"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_inventory_item" "example" {
  device_id = netbox_device.dep_5.id
  name      = "example-8828"
}
