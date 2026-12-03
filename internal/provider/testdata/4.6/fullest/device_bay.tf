resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3186"
  slug = "zzconformance3187"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3188"
  slug            = "zzconformance3189"
  subdevice_role  = "parent"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance3191"
  slug = "zzconformance3192"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance3194"
  slug = "zzconformance3195"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance3203"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance3201"
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance3205"
  slug = "zzconformance3206"
}

resource "netbox_device_bay" "subject" {
  description = "zzconformance3199"
  device_id   = netbox_device.dep_5.id
  enabled     = false
  label       = "zzconformance3197"
  name        = "zzconformance3196"
  owner_id    = netbox_owner.dep_7.id
  tags        = [netbox_tag.dep_8.name]
}
