resource "netbox_tenant_group" "dep_1" {
  name = "zzconformance10869"
  slug = "zzconformance10870"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance10875"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance10873"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance10878"
  slug = "zzconformance10879"
}

resource "netbox_tenant" "subject" {
  comments    = "zzconformance10876"
  description = "zzconformance10871"
  group_id    = netbox_tenant_group.dep_1.id
  name        = "zzconformance10866"
  owner_id    = netbox_owner.dep_3.id
  slug        = "zzconformance10867"
  tags        = [netbox_tag.dep_4.name]
}
