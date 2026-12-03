resource "netbox_owner_group" "dep_1" {
  name = "zzconformance1363"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance1361"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance1365"
  slug = "zzconformance1366"
}

resource "netbox_config_template" "subject" {
  as_attachment     = false
  auto_sync_enabled = false
  debug             = false
  description       = "zzconformance1352"
  file_extension    = "zzconformance13"
  file_name         = "zzconformance1355"
  mime_type         = "zzconformance1354"
  name              = "zzconformance1351"
  owner_id          = netbox_owner.dep_2.id
  tags              = [netbox_tag.dep_3.name]
  template_code     = "zzconformance1353"
}
