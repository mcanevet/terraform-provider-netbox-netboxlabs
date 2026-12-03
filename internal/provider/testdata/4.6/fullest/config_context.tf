resource "netbox_config_context_profile" "dep_1" {
  name = "zzconformance1180"
}

resource "netbox_region" "dep_2" {
  name = "zzconformance1184"
  slug = "zzconformance1185"
}

resource "netbox_site_group" "dep_3" {
  name = "zzconformance1187"
  slug = "zzconformance1188"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance1190"
  slug = "zzconformance1191"
}

resource "netbox_site" "dep_5" {
  name = "zzconformance1196"
  slug = "zzconformance1197"
}

resource "netbox_location" "dep_6" {
  name    = "zzconformance1193"
  site_id = netbox_site.dep_5.id
  slug    = "zzconformance1194"
}

resource "netbox_manufacturer" "dep_7" {
  name = "zzconformance1200"
  slug = "zzconformance1201"
}

resource "netbox_device_type" "dep_8" {
  manufacturer_id = netbox_manufacturer.dep_7.id
  model           = "zzconformance1202"
  slug            = "zzconformance1203"
}

resource "netbox_device_role" "dep_9" {
  name = "zzconformance1205"
  slug = "zzconformance1206"
}

resource "netbox_platform" "dep_10" {
  name = "zzconformance1208"
  slug = "zzconformance1209"
}

resource "netbox_cluster_type" "dep_11" {
  name = "zzconformance1211"
  slug = "zzconformance1212"
}

resource "netbox_cluster_group" "dep_12" {
  name = "zzconformance1214"
  slug = "zzconformance1215"
}

resource "netbox_cluster_type" "dep_13" {
  name = "zzconformance1219"
  slug = "zzconformance1220"
}

resource "netbox_cluster" "dep_14" {
  name    = "zzconformance1217"
  type_id = netbox_cluster_type.dep_13.id
}

resource "netbox_tenant_group" "dep_15" {
  name = "zzconformance1222"
  slug = "zzconformance1223"
}

resource "netbox_tenant" "dep_16" {
  name = "zzconformance1225"
  slug = "zzconformance1226"
}

resource "netbox_owner_group" "dep_17" {
  name = "zzconformance1230"
}

resource "netbox_owner" "dep_18" {
  group_id = netbox_owner_group.dep_17.id
  name     = "zzconformance1228"
}

resource "netbox_config_context" "subject" {
  cluster_group_ids = [netbox_cluster_group.dep_12.id]
  cluster_ids       = [netbox_cluster.dep_14.id]
  cluster_type_ids  = [netbox_cluster_type.dep_11.id]
  data = jsonencode({
    conformance = "zzconformance1231"
  })
  description      = "zzconformance1181"
  device_type_ids  = [netbox_device_type.dep_8.id]
  is_active        = false
  location_ids     = [netbox_location.dep_6.id]
  name             = "zzconformance1177"
  owner_id         = netbox_owner.dep_18.id
  platform_ids     = [netbox_platform.dep_10.id]
  profile_id       = netbox_config_context_profile.dep_1.id
  region_ids       = [netbox_region.dep_2.id]
  role_ids         = [netbox_device_role.dep_9.id]
  site_group_ids   = [netbox_site_group.dep_3.id]
  site_ids         = [netbox_site.dep_4.id]
  tenant_group_ids = [netbox_tenant_group.dep_15.id]
  tenant_ids       = [netbox_tenant.dep_16.id]
  weight           = 1178
}
