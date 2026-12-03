resource "netbox_provider" "dep_1" {
  name = "zzconformance11445"
  slug = "zzconformance11446"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance11453"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance11451"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance11456"
  slug = "zzconformance11457"
}

resource "netbox_provider_network" "subject" {
  comments    = "zzconformance11454"
  description = "zzconformance11449"
  name        = "zzconformance11447"
  owner_id    = netbox_owner.dep_3.id
  provider_id = netbox_provider.dep_1.id
  service_id  = "zzconformance11448"
  tags        = [netbox_tag.dep_4.name]
}
