resource "netbox_virtual_machine_type" "dep_1" {
  name = "zzconformance12678"
  slug = "zzconformance12679"
}

resource "netbox_device_role" "dep_2" {
  name = "zzconformance12681"
  slug = "zzconformance12682"
}

resource "netbox_site" "dep_3" {
  name = "zzconformance12686"
  slug = "zzconformance12687"
}

resource "netbox_cluster_type" "dep_4" {
  name = "zzconformance12691"
  slug = "zzconformance12692"
}

resource "netbox_cluster" "dep_5" {
  name    = "zzconformance12689"
  type_id = netbox_cluster_type.dep_4.id
}

resource "netbox_platform" "dep_6" {
  name = "zzconformance12694"
  slug = "zzconformance12695"
}

resource "netbox_tenant" "dep_7" {
  name = "zzconformance12702"
  slug = "zzconformance12703"
}

resource "netbox_owner_group" "dep_8" {
  name = "zzconformance12707"
}

resource "netbox_owner" "dep_9" {
  group_id = netbox_owner_group.dep_8.id
  name     = "zzconformance12705"
}

resource "netbox_tag" "dep_10" {
  name = "zzconformance12710"
  slug = "zzconformance12711"
}

resource "netbox_config_template" "dep_11" {
  name          = "zzconformance12714"
  template_code = "zzconformance12715"
}

resource "netbox_virtual_machine" "subject" {
  cluster_id         = netbox_cluster.dep_5.id
  comments           = "zzconformance12708"
  config_template_id = netbox_config_template.dep_11.id
  description        = "zzconformance12699"
  disk               = 12698
  local_context_data = jsonencode({
    conformance = "zzconformance12712"
  })
  memory                  = 12697
  name                    = "zzconformance12676"
  owner_id                = netbox_owner.dep_9.id
  platform_id             = netbox_platform.dep_6.id
  role_id                 = netbox_device_role.dep_2.id
  serial                  = "zzconformance12700"
  site_id                 = netbox_site.dep_3.id
  start_on_boot           = "on"
  status                  = "offline"
  tags                    = [netbox_tag.dep_10.name]
  tenant_id               = netbox_tenant.dep_7.id
  vcpus                   = 1.0
  virtual_machine_type_id = netbox_virtual_machine_type.dep_1.id
}
