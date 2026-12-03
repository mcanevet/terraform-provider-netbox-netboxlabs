resource "netbox_route_target" "dep_1" {
  name = "zzconformance7183"
}

resource "netbox_route_target" "dep_2" {
  name = "zzconformance7185"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance7190"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance7188"
}

resource "netbox_tenant" "dep_5" {
  name = "zzconformance7193"
  slug = "zzconformance7194"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance7196"
  slug = "zzconformance7197"
}

resource "netbox_l2vpn" "subject" {
  comments          = "zzconformance7191"
  description       = "zzconformance7186"
  export_target_ids = [netbox_route_target.dep_2.id]
  identifier        = 7177
  import_target_ids = [netbox_route_target.dep_1.id]
  name              = "zzconformance7178"
  owner_id          = netbox_owner.dep_4.id
  slug              = "zzconformance7179"
  status            = "active"
  tags              = [netbox_tag.dep_6.name]
  tenant_id         = netbox_tenant.dep_5.id
  type              = "vpws"
}
