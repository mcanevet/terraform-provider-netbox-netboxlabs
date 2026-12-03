resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance10754"
  slug = "zzconformance10755"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance10756"
  slug            = "zzconformance10757"
}

resource "netbox_manufacturer" "dep_3" {
  name = "zzconformance10766"
  slug = "zzconformance10767"
}

resource "netbox_device_type" "dep_4" {
  manufacturer_id = netbox_manufacturer.dep_3.id
  model           = "zzconformance10768"
  slug            = "zzconformance10769"
}

resource "netbox_power_port_template" "dep_5" {
  device_type_id = netbox_device_type.dep_4.id
  name           = "zzconformance10763"
}

resource "netbox_power_outlet_template" "subject" {
  color          = "002a09"
  description    = "zzconformance10771"
  device_type_id = netbox_device_type.dep_4.id
  feed_leg       = "A"
  label          = "zzconformance10759"
  name           = "zzconformance10758"
  power_port_id  = netbox_power_port_template.dep_5.id
  type           = "iec-60320-c5"
}
