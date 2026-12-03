resource "netbox_config_context_profile" "dep_1" {
  name = "zzconformance1197"
}

resource "netbox_region" "dep_2" {
  name = "zzconformance1201"
  slug = "zzconformance1202"
}

resource "netbox_site_group" "dep_3" {
  name = "zzconformance1204"
  slug = "zzconformance1205"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1207"
  slug = "zzconformance1208"
}

resource "netbox_site" "dep_5" {
  name = "zzconformance1213"
  slug = "zzconformance1214"
}

resource "netbox_location" "dep_6" {
  name    = "zzconformance1210"
  site_id = netbox_site.dep_5.id
  slug    = "zzconformance1211"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance1217"
  slug = "zzconformance1218"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "zzconformance1219"
  slug            = "zzconformance1220"
}

resource "netbox_device_role" "dep_9" {
  name = "zzconformance1222"
  slug = "zzconformance1223"
}

resource "netbox_platform" "dep_10" {
  name = "zzconformance1225"
  slug = "zzconformance1226"
}

resource "netbox_cluster_type" "dep_11" {
  name = "zzconformance1228"
  slug = "zzconformance1229"
}

resource "netbox_cluster_group" "dep_12" {
  name = "zzconformance1231"
  slug = "zzconformance1232"
}

resource "netbox_cluster_type" "dep_13" {
  name = "zzconformance1236"
  slug = "zzconformance1237"
}

resource "netbox_cluster" "dep_14" {
  name    = "zzconformance1234"
  type_id = netbox_cluster_type.dep_13.id
}

resource "netbox_tenant_group" "dep_15" {
  name = "zzconformance1239"
  slug = "zzconformance1240"
}

resource "netbox_tenant" "dep_16" {
  name = "zzconformance1242"
  slug = "zzconformance1243"
}

resource "netbox_owner_group" "dep_17" {
  name = "zzconformance1247"
}

resource "netbox_owner" "dep_18" {
  group_id = netbox_owner_group.dep_17.id
  name     = "zzconformance1245"
}

resource "netbox_config_context" "subject" {
  cluster_group_ids = [netbox_cluster_group.dep_12.id]
  cluster_ids       = [netbox_cluster.dep_14.id]
  cluster_type_ids  = [netbox_cluster_type.dep_11.id]
  data = jsonencode({
    conformance = "zzconformance1248"
  })
  description      = "zzconformance1198"
  device_type_ids  = [netbox_device_type.dep_8.id]
  is_active        = false
  location_ids     = [netbox_location.dep_6.id]
  name             = "zzconformance1194"
  owner_id         = netbox_owner.dep_18.id
  platform_ids     = [netbox_platform.dep_10.id]
  profile_id       = netbox_config_context_profile.dep_1.id
  region_ids       = [netbox_region.dep_2.id]
  role_ids         = [netbox_device_role.dep_9.id]
  site_group_ids   = [netbox_site_group.dep_3.id]
  site_ids         = [netbox_site.dep_4.id]
  tenant_group_ids = [netbox_tenant_group.dep_15.id]
  tenant_ids       = [netbox_tenant.dep_16.id]
  weight           = 1195
}
