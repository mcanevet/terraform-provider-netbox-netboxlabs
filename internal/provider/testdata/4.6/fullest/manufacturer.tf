resource "netbox_owner_group" "dep_1" {
  name = "zzconformance7451"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance7449"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance7454"
  slug = "zzconformance7455"
}

resource "netbox_manufacturer" "subject" {
  comments    = "zzconformance7452"
  description = "zzconformance7447"
  name        = "zzconformance7445"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance7446"
  tags        = [netbox_tag.dep_3.name]
}
