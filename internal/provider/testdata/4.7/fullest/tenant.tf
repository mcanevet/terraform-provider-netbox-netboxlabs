resource "netbox_tenant_group" "dep_1" {
  name = "zzconformance12865"
  slug = "zzconformance12866"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance12871"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance12869"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance12874"
  slug = "zzconformance12875"
}

resource "netbox_tenant" "subject" {
  comments    = "zzconformance12872"
  description = "zzconformance12867"
  group_id    = netbox_tenant_group.dep_1.id
  name        = "zzconformance12862"
  owner_id    = netbox_owner.dep_3.id
  slug        = "zzconformance12863"
  tags        = [netbox_tag.dep_4.name]
}
