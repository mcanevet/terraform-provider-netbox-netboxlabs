resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4394"
  slug = "zzconformance4395"
}

resource "netbox_platform" "dep_2" {
  name = "zzconformance4397"
  slug = "zzconformance4398"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance4415"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance4413"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance4418"
  slug = "zzconformance4419"
}

resource "netbox_device_type" "subject" {
  airflow                  = "front-to-rear"
  comments                 = "zzconformance4416"
  cooling_method           = "air"
  default_platform_id      = netbox_platform.dep_2.id
  description              = "zzconformance4411"
  end_of_life              = "2020-01-01"
  exclude_from_utilization = false
  is_full_depth            = false
  manufacturer_id          = netbox_manufacturer.dep_1.id
  model                    = "zzconformance4399"
  owner_id                 = netbox_owner.dep_4.id
  part_number              = "zzconformance4401"
  slug                     = "zzconformance4400"
  subdevice_role           = "parent"
  tags                     = [netbox_tag.dep_5.name]
  u_height                 = 1.0
  weight                   = 1.0
  weight_unit              = "kg"
}
