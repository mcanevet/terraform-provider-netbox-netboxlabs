resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance13808"
  slug = "zzconformance13809"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance13810"
  slug            = "zzconformance13811"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance13813"
  slug = "zzconformance13814"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance13816"
  slug = "zzconformance13817"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance13822"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance13820"
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance13825"
  slug = "zzconformance13826"
}

resource "netbox_virtual_chassis" "subject" {
  comments    = "zzconformance13823"
  description = "zzconformance13818"
  domain      = "zzconformance13804"
  master_id   = netbox_device.dep_5.id
  name        = "zzconformance13803"
  owner_id    = netbox_owner.dep_7.id
  tags        = [netbox_tag.dep_8.name]
}
