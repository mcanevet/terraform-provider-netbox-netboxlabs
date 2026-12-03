resource "netbox_owner_group" "dep_1" {
  name = "zzconformance4556"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance4554"
}

resource "netbox_export_template" "subject" {
  as_attachment     = false
  auto_sync_enabled = false
  description       = "zzconformance4546"
  file_extension    = "zzconformance45"
  file_name         = "zzconformance4549"
  mime_type         = "zzconformance4548"
  name              = "zzconformance4545"
  object_types      = []
  owner_id          = netbox_owner.dep_2.id
  template_code     = "zzconformance4547"
}
