resource "netbox_owner_group" "dep_1" {
  name = "zzconformance11747"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance11745"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance11750"
  slug = "zzconformance11751"
}

resource "netbox_rack_group" "subject" {
  comments    = "zzconformance11748"
  description = "zzconformance11743"
  name        = "zzconformance11741"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance11742"
  tags        = [netbox_tag.dep_3.name]
}
