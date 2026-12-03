resource "netbox_manufacturer" "dep_1" {
  name = "example-4249"
  slug = "example-4250"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "example-4251"
  slug            = "example-4252"
  subdevice_role  = "parent"
}

resource "netbox_device_bay_template" "example" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "example-4253"
}
