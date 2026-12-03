resource "netbox_tenant" "dep_1" {
  name = "zzconformance10389"
  slug = "zzconformance10390"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance10395"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance10393"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance10398"
  slug = "zzconformance10399"
}

resource "netbox_route_target" "subject" {
  comments    = "zzconformance10396"
  description = "zzconformance10391"
  name        = "zzconformance10387"
  owner_id    = netbox_owner.dep_3.id
  tags        = [netbox_tag.dep_4.name]
  tenant_id   = netbox_tenant.dep_1.id
}
