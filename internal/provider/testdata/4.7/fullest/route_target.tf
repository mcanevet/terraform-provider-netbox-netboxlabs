resource "netbox_tenant" "dep_1" {
  name = "zzconformance12405"
  slug = "zzconformance12406"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance12411"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance12409"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance12414"
  slug = "zzconformance12415"
}

resource "netbox_route_target" "subject" {
  comments    = "zzconformance12412"
  description = "zzconformance12407"
  name        = "zzconformance12403"
  owner_id    = netbox_owner.dep_3.id
  tags        = [netbox_tag.dep_4.name]
  tenant_id   = netbox_tenant.dep_1.id
}
