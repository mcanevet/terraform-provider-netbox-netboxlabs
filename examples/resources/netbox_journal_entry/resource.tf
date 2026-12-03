resource "netbox_site" "dep_1" {
  name = "example-9032"
  slug = "example-9033"
}

resource "netbox_journal_entry" "example" {
  assigned_object_id   = netbox_site.dep_1.id
  assigned_object_type = "dcim.site"
  comments             = "example-9031"
}
