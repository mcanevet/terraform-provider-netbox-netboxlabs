resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3908"
  slug = "zzconformance3909"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3910"
  slug            = "zzconformance3911"
}

resource "netbox_front_port_template" "subject" {
  device_type_id = netbox_device_type.dep_2.id
  name           = "zzconformance3904"
  type           = "8p8c"
}
