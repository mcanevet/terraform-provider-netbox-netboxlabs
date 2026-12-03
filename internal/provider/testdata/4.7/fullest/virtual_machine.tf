resource "netbox_virtual_machine_type" "dep_1" {
  name = "zzconformance14623"
  slug = "zzconformance14624"
}

resource "netbox_device_role" "dep_2" {
  name = "zzconformance14626"
  slug = "zzconformance14627"
}

resource "netbox_site" "dep_3" {
  name = "zzconformance14631"
  slug = "zzconformance14632"
}

resource "netbox_cluster_type" "dep_4" {
  name = "zzconformance14636"
  slug = "zzconformance14637"
}

resource "netbox_cluster" "dep_5" {
  name    = "zzconformance14634"
  type_id = netbox_cluster_type.dep_4.id
}

resource "netbox_platform" "dep_6" {
  name = "zzconformance14639"
  slug = "zzconformance14640"
}

resource "netbox_tenant" "dep_7" {
  name = "zzconformance14647"
  slug = "zzconformance14648"
}

resource "netbox_owner_group" "dep_8" {
  name = "zzconformance14652"
}

resource "netbox_owner" "dep_9" {
  group_id = netbox_owner_group.dep_8.id
  name     = "zzconformance14650"
}

resource "netbox_tag" "dep_10" {
  name = "zzconformance14655"
  slug = "zzconformance14656"
}

resource "netbox_config_template" "dep_11" {
  name          = "zzconformance14659"
  template_code = "zzconformance14660"
}

resource "netbox_virtual_machine" "subject" {
  cluster_id         = netbox_cluster.dep_5.id
  comments           = "zzconformance14653"
  config_template_id = netbox_config_template.dep_11.id
  description        = "zzconformance14644"
  disk               = 14643
  local_context_data = jsonencode({
    conformance = "zzconformance14657"
  })
  memory                  = 14642
  name                    = "zzconformance14621"
  owner_id                = netbox_owner.dep_9.id
  platform_id             = netbox_platform.dep_6.id
  role_id                 = netbox_device_role.dep_2.id
  serial                  = "zzconformance14645"
  site_id                 = netbox_site.dep_3.id
  start_on_boot           = "on"
  status                  = "offline"
  tags                    = [netbox_tag.dep_10.name]
  tenant_id               = netbox_tenant.dep_7.id
  vcpus                   = 1.0
  virtual_machine_type_id = netbox_virtual_machine_type.dep_1.id
}
