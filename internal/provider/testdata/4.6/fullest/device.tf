resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3006"
  slug = "zzconformance3007"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3008"
  slug            = "zzconformance3009"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance3011"
  slug = "zzconformance3012"
}

resource "netbox_tenant" "dep_4" {
  name = "zzconformance3014"
  slug = "zzconformance3015"
}

resource "netbox_platform" "dep_5" {
  name = "zzconformance3017"
  slug = "zzconformance3018"
}

resource "netbox_site" "dep_6" {
  name = "zzconformance3022"
  slug = "zzconformance3023"
}

resource "netbox_site" "dep_7" {
  name = "zzconformance3028"
  slug = "zzconformance3029"
}

resource "netbox_location" "dep_8" {
  name    = "zzconformance3025"
  site_id = netbox_site.dep_7.id
  slug    = "zzconformance3026"
}

resource "netbox_cluster_type" "dep_9" {
  name = "zzconformance3037"
  slug = "zzconformance3038"
}

resource "netbox_cluster" "dep_10" {
  name    = "zzconformance3035"
  type_id = netbox_cluster_type.dep_9.id
}

resource "netbox_virtual_chassis" "dep_11" {
  name = "zzconformance3040"
}

resource "netbox_owner_group" "dep_12" {
  name = "zzconformance3047"
}

resource "netbox_owner" "dep_13" {
  group_id = netbox_owner_group.dep_12.id
  name     = "zzconformance3045"
}

resource "netbox_config_template" "dep_14" {
  name          = "zzconformance3050"
  template_code = "zzconformance3051"
}

resource "netbox_tag" "dep_15" {
  name = "zzconformance3054"
  slug = "zzconformance3055"
}

resource "netbox_device" "subject" {
  airflow            = "front-to-rear"
  asset_tag          = "zzconformance3020"
  cluster_id         = netbox_cluster.dep_10.id
  comments           = "zzconformance3048"
  config_template_id = netbox_config_template.dep_14.id
  description        = "zzconformance3043"
  device_type_id     = netbox_device_type.dep_2.id
  latitude           = 1.0
  local_context_data = jsonencode({
    conformance = "zzconformance3052"
  })
  location_id        = netbox_location.dep_8.id
  longitude          = 1.0
  name               = "zzconformance3003"
  owner_id           = netbox_owner.dep_13.id
  platform_id        = netbox_platform.dep_5.id
  role_id            = netbox_device_role.dep_3.id
  serial             = "zzconformance3019"
  site_id            = netbox_site.dep_7.id
  status             = "offline"
  tags               = [netbox_tag.dep_15.name]
  tenant_id          = netbox_tenant.dep_4.id
  vc_position        = 0
  vc_priority        = 0
  virtual_chassis_id = netbox_virtual_chassis.dep_11.id
}
