resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance11780"
  slug = "zzconformance11781"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance11782"
  slug            = "zzconformance11783"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance11785"
  slug = "zzconformance11786"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance11788"
  slug = "zzconformance11789"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance11794"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance11792"
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance11797"
  slug = "zzconformance11798"
}

resource "netbox_virtual_chassis" "subject" {
  comments    = "zzconformance11795"
  description = "zzconformance11790"
  domain      = "zzconformance11776"
  master_id   = netbox_device.dep_5.id
  name        = "zzconformance11775"
  owner_id    = netbox_owner.dep_7.id
  tags        = [netbox_tag.dep_8.name]
}
