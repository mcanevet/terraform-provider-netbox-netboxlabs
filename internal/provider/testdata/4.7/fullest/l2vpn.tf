resource "netbox_route_target" "dep_1" {
  name = "zzconformance9101"
}

resource "netbox_route_target" "dep_2" {
  name = "zzconformance9103"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance9108"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance9106"
}

resource "netbox_tenant" "dep_5" {
  name = "zzconformance9111"
  slug = "zzconformance9112"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance9114"
  slug = "zzconformance9115"
}

resource "netbox_l2vpn" "subject" {
  comments          = "zzconformance9109"
  description       = "zzconformance9104"
  export_target_ids = [netbox_route_target.dep_2.id]
  identifier        = 9095
  import_target_ids = [netbox_route_target.dep_1.id]
  name              = "zzconformance9096"
  owner_id          = netbox_owner.dep_4.id
  slug              = "zzconformance9097"
  status            = "active"
  tags              = [netbox_tag.dep_6.name]
  tenant_id         = netbox_tenant.dep_5.id
  type              = "vpws"
}
