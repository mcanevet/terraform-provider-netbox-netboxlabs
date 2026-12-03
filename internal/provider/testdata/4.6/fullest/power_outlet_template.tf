resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance8752"
  slug = "zzconformance8753"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance8754"
  slug            = "zzconformance8755"
}

resource "netbox_manufacturer" "dep_3" {
  name = "zzconformance8764"
  slug = "zzconformance8765"
}

resource "netbox_device_type" "dep_4" {
  manufacturer_id = netbox_manufacturer.dep_3.id
  model           = "zzconformance8766"
  slug            = "zzconformance8767"
}

resource "netbox_power_port_template" "dep_5" {
  device_type_id = netbox_device_type.dep_4.id
  name           = "zzconformance8761"
}

resource "netbox_power_outlet_template" "subject" {
  color          = "002237"
  description    = "zzconformance8769"
  device_type_id = netbox_device_type.dep_4.id
  feed_leg       = "A"
  label          = "zzconformance8757"
  name           = "zzconformance8756"
  power_port_id  = netbox_power_port_template.dep_5.id
  type           = "iec-60320-c5"
}
