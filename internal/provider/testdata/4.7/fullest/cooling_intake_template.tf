resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance2666"
  slug = "zzconformance2667"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance2668"
  slug            = "zzconformance2669"
}

resource "netbox_cooling_intake_template" "subject" {
  description    = "zzconformance2677"
  device_type_id = netbox_device_type.dep_2.id
  diameter       = 1.0
  diameter_unit  = "mm"
  label          = "zzconformance2671"
  max_flow       = 1.0
  max_flow_unit  = "lpm"
  name           = "zzconformance2670"
  type           = "uqd"
}
