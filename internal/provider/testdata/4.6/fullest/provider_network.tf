resource "netbox_provider" "dep_1" {
  name = "zzconformance9443"
  slug = "zzconformance9444"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance9451"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance9449"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance9454"
  slug = "zzconformance9455"
}

resource "netbox_provider_network" "subject" {
  comments    = "zzconformance9452"
  description = "zzconformance9447"
  name        = "zzconformance9445"
  owner_id    = netbox_owner.dep_3.id
  provider_id = netbox_provider.dep_1.id
  service_id  = "zzconformance9446"
  tags        = [netbox_tag.dep_4.name]
}
