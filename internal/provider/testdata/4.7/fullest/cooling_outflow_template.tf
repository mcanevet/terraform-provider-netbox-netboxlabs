resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3026"
  slug = "zzconformance3027"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3028"
  slug            = "zzconformance3029"
}

resource "netbox_manufacturer" "dep_3" {
  name = "zzconformance3039"
  slug = "zzconformance3040"
}

resource "netbox_device_type" "dep_4" {
  manufacturer_id = netbox_manufacturer.dep_3.id
  model           = "zzconformance3041"
  slug            = "zzconformance3042"
}

resource "netbox_cooling_intake_template" "dep_5" {
  device_type_id = netbox_device_type.dep_4.id
  name           = "zzconformance3036"
}

resource "netbox_cooling_outflow_template" "subject" {
  cooling_intake_id = netbox_cooling_intake_template.dep_5.id
  description       = "zzconformance3043"
  device_type_id    = netbox_device_type.dep_4.id
  diameter          = 1.0
  diameter_unit     = "mm"
  label             = "zzconformance3031"
  name              = "zzconformance3030"
  type              = "uqd"
}
