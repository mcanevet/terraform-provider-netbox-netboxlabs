resource "netbox_tenant_group" "dep_1" {
  name = "zzconformance10916"
  slug = "zzconformance10917"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance10920"
  slug = "zzconformance10921"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance10925"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance10923"
}

resource "netbox_tenant_group" "subject" {
  comments    = "zzconformance10926"
  description = "zzconformance10918"
  name        = "zzconformance10913"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_tenant_group.dep_1.id
  slug        = "zzconformance10914"
  tags        = [netbox_tag.dep_2.name]
}
