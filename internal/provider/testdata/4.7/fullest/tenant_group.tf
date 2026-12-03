resource "netbox_tenant_group" "dep_1" {
  name = "zzconformance12912"
  slug = "zzconformance12913"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance12916"
  slug = "zzconformance12917"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance12921"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance12919"
}

resource "netbox_tenant_group" "subject" {
  comments    = "zzconformance12922"
  description = "zzconformance12914"
  name        = "zzconformance12909"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_tenant_group.dep_1.id
  slug        = "zzconformance12910"
  tags        = [netbox_tag.dep_2.name]
}
