resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance0393"
  slug = "zzconformance0394"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance0395"
  slug            = "zzconformance0396"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance0398"
  slug = "zzconformance0399"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance0401"
  slug = "zzconformance0402"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_device_interface" "dep_6" {
  device_id = netbox_device.dep_5.id
  name      = "zzconformance0403"
  type      = "1000base-t"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance0408"
  slug = "zzconformance0409"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "zzconformance0410"
  slug            = "zzconformance0411"
}

resource "netbox_device_role" "dep_9" {
  name = "zzconformance0413"
  slug = "zzconformance0414"
}

resource "netbox_site" "dep_10" {
  name = "zzconformance0416"
  slug = "zzconformance0417"
}

resource "netbox_device" "dep_11" {
  device_type_id = netbox_device_type.dep_8.id
  role_id        = netbox_device_role.dep_9.id
  site_id        = netbox_site.dep_10.id
}

resource "netbox_device_interface" "dep_12" {
  device_id = netbox_device.dep_11.id
  name      = "zzconformance0418"
  type      = "1000base-t"
}

resource "netbox_tenant" "dep_13" {
  name = "zzconformance0423"
  slug = "zzconformance0424"
}

resource "netbox_cable_bundle" "dep_14" {
  name = "zzconformance0426"
}

resource "netbox_owner_group" "dep_15" {
  name = "zzconformance0435"
}

resource "netbox_owner" "dep_16" {
  group_id = netbox_owner_group.dep_15.id
  name     = "zzconformance0433"
}

resource "netbox_tag" "dep_17" {
  name = "zzconformance0438"
  slug = "zzconformance0439"
}

resource "netbox_cable" "subject" {
  a_terminations = [{
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.dep_6.id
  }]
  b_terminations = [{
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.dep_12.id
  }]
  bundle_id   = netbox_cable_bundle.dep_14.id
  color       = "0001ac"
  comments    = "zzconformance0436"
  description = "zzconformance0431"
  label       = "zzconformance0427"
  length      = 1.0
  length_unit = "km"
  owner_id    = netbox_owner.dep_16.id
  profile     = "single-1c1p"
  status      = "connected"
  tags        = [netbox_tag.dep_17.name]
  tenant_id   = netbox_tenant.dep_13.id
  type        = "cat3"
}
