resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4028"
  slug = "zzconformance4029"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4030"
  slug            = "zzconformance4031"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance4033"
  slug = "zzconformance4034"
}

resource "netbox_tenant" "dep_4" {
  name = "zzconformance4036"
  slug = "zzconformance4037"
}

resource "netbox_platform" "dep_5" {
  name = "zzconformance4039"
  slug = "zzconformance4040"
}

resource "netbox_site" "dep_6" {
  name = "zzconformance4044"
  slug = "zzconformance4045"
}

resource "netbox_site" "dep_7" {
  name = "zzconformance4050"
  slug = "zzconformance4051"
}

resource "netbox_location" "dep_8" {
  name    = "zzconformance4047"
  site_id = netbox_site.dep_7.id
  slug    = "zzconformance4048"
}

resource "netbox_cluster_type" "dep_9" {
  name = "zzconformance4060"
  slug = "zzconformance4061"
}

resource "netbox_cluster" "dep_10" {
  name    = "zzconformance4058"
  type_id = netbox_cluster_type.dep_9.id
}

resource "netbox_virtual_chassis" "dep_11" {
  name = "zzconformance4063"
}

resource "netbox_owner_group" "dep_12" {
  name = "zzconformance4070"
}

resource "netbox_owner" "dep_13" {
  group_id = netbox_owner_group.dep_12.id
  name     = "zzconformance4068"
}

resource "netbox_config_template" "dep_14" {
  name          = "zzconformance4073"
  template_code = "zzconformance4074"
}

resource "netbox_tag" "dep_15" {
  name = "zzconformance4077"
  slug = "zzconformance4078"
}

resource "netbox_device" "subject" {
  airflow            = "front-to-rear"
  asset_tag          = "zzconformance4042"
  cluster_id         = netbox_cluster.dep_10.id
  comments           = "zzconformance4071"
  config_template_id = netbox_config_template.dep_14.id
  cooling_method     = "air"
  description        = "zzconformance4066"
  device_type_id     = netbox_device_type.dep_2.id
  latitude           = 1.0
  local_context_data = jsonencode({
    conformance = "zzconformance4075"
  })
  location_id        = netbox_location.dep_8.id
  longitude          = 1.0
  name               = "zzconformance4025"
  owner_id           = netbox_owner.dep_13.id
  platform_id        = netbox_platform.dep_5.id
  role_id            = netbox_device_role.dep_3.id
  serial             = "zzconformance4041"
  site_id            = netbox_site.dep_7.id
  status             = "offline"
  tags               = [netbox_tag.dep_15.name]
  tenant_id          = netbox_tenant.dep_4.id
  vc_position        = 0
  vc_priority        = 0
  virtual_chassis_id = netbox_virtual_chassis.dep_11.id
}
