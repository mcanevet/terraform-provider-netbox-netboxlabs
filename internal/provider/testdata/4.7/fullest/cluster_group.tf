resource "netbox_owner_group" "dep_1" {
  name = "zzconformance0970"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance0968"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance0973"
  slug = "zzconformance0974"
}

resource "netbox_cluster_group" "subject" {
  comments    = "zzconformance0971"
  description = "zzconformance0966"
  name        = "zzconformance0964"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance0965"
  tags        = [netbox_tag.dep_3.name]
}
