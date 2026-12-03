resource "netbox_tenant" "dep_1" {
  name = "zzconformance11708"
  slug = "zzconformance11709"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance11715"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance11713"
}

resource "netbox_route_target" "dep_4" {
  name = "zzconformance11718"
}

resource "netbox_route_target" "dep_5" {
  name = "zzconformance11720"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance11722"
  slug = "zzconformance11723"
}

resource "netbox_vrf" "subject" {
  comments          = "zzconformance11716"
  description       = "zzconformance11711"
  enforce_unique    = false
  export_target_ids = [netbox_route_target.dep_5.id]
  import_target_ids = [netbox_route_target.dep_4.id]
  name              = "zzconformance11705"
  owner_id          = netbox_owner.dep_3.id
  rd                = "zzconformance11706"
  tags              = [netbox_tag.dep_6.name]
  tenant_id         = netbox_tenant.dep_1.id
}
