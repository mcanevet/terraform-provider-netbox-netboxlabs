resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9873"
  slug = "zzconformance9874"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9875"
  slug            = "zzconformance9876"
}

resource "netbox_module_bay_type" "dep_3" {
  name = "zzconformance9883"
  slug = "zzconformance9884"
}

resource "netbox_module_bay_template" "subject" {
  description         = "zzconformance9881"
  device_type_id      = netbox_device_type.dep_2.id
  enabled             = false
  label               = "zzconformance9878"
  module_bay_type_ids = [netbox_module_bay_type.dep_3.id]
  name                = "zzconformance9877"
  position            = "zzconformance9879"
}
