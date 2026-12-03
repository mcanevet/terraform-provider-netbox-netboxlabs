resource "netbox_owner_group" "dep_1" {
  name = "zzconformance0991"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance0989"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance0994"
  slug = "zzconformance0995"
}

resource "netbox_cluster_type" "subject" {
  comments    = "zzconformance0992"
  description = "zzconformance0987"
  name        = "zzconformance0985"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance0986"
  tags        = [netbox_tag.dep_3.name]
}
