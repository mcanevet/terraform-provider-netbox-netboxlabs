resource "netbox_owner_group" "dep_1" {
  name = "zzconformance3546"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance3544"
}

resource "netbox_export_template" "subject" {
  as_attachment  = false
  description    = "zzconformance3537"
  file_extension = "zzconformance35"
  file_name      = "zzconformance3540"
  mime_type      = "zzconformance3539"
  name           = "zzconformance3536"
  object_types   = []
  owner_id       = netbox_owner.dep_2.id
  template_code  = "zzconformance3538"
}
