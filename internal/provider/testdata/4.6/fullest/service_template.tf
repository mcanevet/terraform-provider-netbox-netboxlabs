resource "netbox_owner_group" "dep_1" {
  name = "zzconformance10595"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance10593"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance10598"
  slug = "zzconformance10599"
}

resource "netbox_service_template" "subject" {
  comments    = "zzconformance10596"
  description = "zzconformance10591"
  name        = "zzconformance10588"
  owner_id    = netbox_owner.dep_2.id
  ports       = [1]
  protocol    = "tcp"
  tags        = [netbox_tag.dep_3.name]
}
