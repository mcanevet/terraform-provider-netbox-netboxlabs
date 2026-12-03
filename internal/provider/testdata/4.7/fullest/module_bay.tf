resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9732"
  slug = "zzconformance9733"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9734"
  slug            = "zzconformance9735"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance9737"
  slug = "zzconformance9738"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance9740"
  slug = "zzconformance9741"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance9746"
  slug = "zzconformance9747"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance9748"
  slug            = "zzconformance9749"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance9751"
  slug = "zzconformance9752"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance9754"
  slug = "zzconformance9755"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_manufacturer" "dep_11" {
  name = "zzconformance9760"
  slug = "zzconformance9761"
}

resource "netbox_device_type" "dep_12" {
  manufacturer_id = netbox_manufacturer.dep_11.id
  model           = "zzconformance9762"
  slug            = "zzconformance9763"
}

resource "netbox_device_role" "dep_13" {
  name = "zzconformance9765"
  slug = "zzconformance9766"
}

resource "netbox_site" "dep_14" {
  name = "zzconformance9768"
  slug = "zzconformance9769"
}

resource "netbox_device" "dep_15" {
  device_type_id = netbox_device_type.dep_12.id
  role_id        = netbox_device_role.dep_13.id
  site_id        = netbox_site.dep_14.id
}

resource "netbox_module_bay" "dep_16" {
  device_id = netbox_device.dep_15.id
  name      = "zzconformance9770"
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance9773"
  slug = "zzconformance9774"
}

resource "netbox_module_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance9775"
}

resource "netbox_module" "dep_19" {
  device_id      = netbox_device.dep_15.id
  module_bay_id  = netbox_module_bay.dep_16.id
  module_type_id = netbox_module_type.dep_18.id
}

resource "netbox_module_bay_type" "dep_20" {
  name = "zzconformance9782"
  slug = "zzconformance9783"
}

resource "netbox_owner_group" "dep_21" {
  name = "zzconformance9787"
}

resource "netbox_owner" "dep_22" {
  group_id = netbox_owner_group.dep_21.id
  name     = "zzconformance9785"
}

resource "netbox_tag" "dep_23" {
  name = "zzconformance9789"
  slug = "zzconformance9790"
}

resource "netbox_module_bay" "subject" {
  description         = "zzconformance9780"
  device_id           = netbox_device.dep_5.id
  enabled             = false
  label               = "zzconformance9777"
  module_bay_type_ids = [netbox_module_bay_type.dep_20.id]
  module_id           = netbox_module.dep_19.id
  name                = "zzconformance9776"
  owner_id            = netbox_owner.dep_22.id
  position            = "zzconformance9778"
  tags                = [netbox_tag.dep_23.name]
}
