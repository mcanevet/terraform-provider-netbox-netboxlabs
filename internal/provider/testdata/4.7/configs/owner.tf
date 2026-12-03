resource "netbox_owner_group" "dep_1" {
  name = "zzconformance10145"
}

resource "netbox_owner" "subject" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance10143"
}
