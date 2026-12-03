resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance7120"
  username    = "zzconformance7119"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance7124"
  slug = "zzconformance7125"
}

resource "netbox_site" "dep_3" {
  name = "zzconformance7126"
  slug = "zzconformance7127"
}

resource "netbox_journal_entry" "subject" {
  assigned_object_id   = netbox_site.dep_3.id
  assigned_object_type = "dcim.site"
  comments             = "zzconformance7122"
  created_by_id        = netbox_user.dep_1.id
  kind                 = "info"
  tags                 = [netbox_tag.dep_2.name]
}
