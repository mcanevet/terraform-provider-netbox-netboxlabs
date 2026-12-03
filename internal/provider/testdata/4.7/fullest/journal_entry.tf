resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance9038"
  username    = "zzconformance9037"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance9042"
  slug = "zzconformance9043"
}

resource "netbox_site" "dep_3" {
  name = "zzconformance9044"
  slug = "zzconformance9045"
}

resource "netbox_journal_entry" "subject" {
  assigned_object_id   = netbox_site.dep_3.id
  assigned_object_type = "dcim.site"
  comments             = "zzconformance9040"
  created_by_id        = netbox_user.dep_1.id
  kind                 = "info"
  tags                 = [netbox_tag.dep_2.name]
}
