resource "netbox_tenant" "dep_1" {
  name = "zzconformance13736"
  slug = "zzconformance13737"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance13743"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance13741"
}

resource "netbox_route_target" "dep_4" {
  name = "zzconformance13746"
}

resource "netbox_route_target" "dep_5" {
  name = "zzconformance13748"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance13750"
  slug = "zzconformance13751"
}

resource "netbox_vrf" "subject" {
  comments          = "zzconformance13744"
  description       = "zzconformance13739"
  enforce_unique    = false
  export_target_ids = [netbox_route_target.dep_5.id]
  import_target_ids = [netbox_route_target.dep_4.id]
  name              = "zzconformance13733"
  owner_id          = netbox_owner.dep_3.id
  rd                = "zzconformance13734"
  tags              = [netbox_tag.dep_6.name]
  tenant_id         = netbox_tenant.dep_1.id
}
