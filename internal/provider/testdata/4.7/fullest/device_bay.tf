resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4209"
  slug = "zzconformance4210"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4211"
  slug            = "zzconformance4212"
  subdevice_role  = "parent"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance4214"
  slug = "zzconformance4215"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance4217"
  slug = "zzconformance4218"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance4226"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance4224"
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance4228"
  slug = "zzconformance4229"
}

resource "netbox_device_bay" "subject" {
  description = "zzconformance4222"
  device_id   = netbox_device.dep_5.id
  enabled     = false
  label       = "zzconformance4220"
  name        = "zzconformance4219"
  owner_id    = netbox_owner.dep_7.id
  tags        = [netbox_tag.dep_8.name]
}
