resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3367"
  slug = "zzconformance3368"
}

resource "netbox_platform" "dep_2" {
  name = "zzconformance3370"
  slug = "zzconformance3371"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance3386"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance3384"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance3389"
  slug = "zzconformance3390"
}

resource "netbox_device_type" "subject" {
  airflow                  = "front-to-rear"
  comments                 = "zzconformance3387"
  default_platform_id      = netbox_platform.dep_2.id
  description              = "zzconformance3382"
  exclude_from_utilization = false
  is_full_depth            = false
  manufacturer_id          = netbox_manufacturer.dep_1.id
  model                    = "zzconformance3372"
  owner_id                 = netbox_owner.dep_4.id
  part_number              = "zzconformance3374"
  slug                     = "zzconformance3373"
  subdevice_role           = "parent"
  tags                     = [netbox_tag.dep_5.name]
  u_height                 = 1.0
  weight                   = 1.0
  weight_unit              = "kg"
}
