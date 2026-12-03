resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10254"
  slug = "zzconformance10255"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10256"
  slug            = "zzconformance10257"
}

resource "netbox_rear_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance10250"
  type           = "8p8c"
}
