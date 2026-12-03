resource "netbox_owner_group" "dep_1" {
  name = "zzconformance1346"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance1344"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance1348"
  slug = "zzconformance1349"
}

resource "netbox_config_template" "subject" {
  as_attachment     = false
  auto_sync_enabled = false
  debug             = false
  description       = "zzconformance1335"
  file_extension    = "zzconformance13"
  file_name         = "zzconformance1338"
  mime_type         = "zzconformance1337"
  name              = "zzconformance1334"
  owner_id          = netbox_owner.dep_2.id
  tags              = [netbox_tag.dep_3.name]
  template_code     = "zzconformance1336"
}
