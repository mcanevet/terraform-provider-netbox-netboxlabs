resource "netbox_tenant" "dep_1" {
  name = "zzconformance0615"
  slug = "zzconformance0616"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance0620"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance0618"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance0623"
  slug = "zzconformance0624"
}

resource "netbox_circuit_group" "subject" {
  comments    = "zzconformance0621"
  description = "zzconformance0613"
  name        = "zzconformance0611"
  owner_id    = netbox_owner.dep_3.id
  slug        = "zzconformance0612"
  tags        = [netbox_tag.dep_4.name]
  tenant_id   = netbox_tenant.dep_1.id
}
