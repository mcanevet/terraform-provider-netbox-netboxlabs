resource "netbox_owner_group" "dep_1" {
  name = "zzconformance10353"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance10351"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance10356"
  slug = "zzconformance10357"
}

resource "netbox_role" "subject" {
  comments    = "zzconformance10354"
  description = "zzconformance10349"
  name        = "zzconformance10346"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance10347"
  tags        = [netbox_tag.dep_3.name]
  weight      = 10348
}
