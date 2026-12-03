resource "netbox_site" "dep_1" {
  name = "zzconformance9032"
  slug = "zzconformance9033"
}

resource "netbox_journal_entry" "subject" {
  assigned_object_id   = netbox_site.dep_1.id
  assigned_object_type = "dcim.site"
  comments             = "zzconformance9031"
}
