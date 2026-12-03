resource "netbox_owner_group" "dep_1" {
  name = "zzconformance12369"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance12367"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance12372"
  slug = "zzconformance12373"
}

resource "netbox_role" "subject" {
  comments    = "zzconformance12370"
  description = "zzconformance12365"
  name        = "zzconformance12362"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance12363"
  tags        = [netbox_tag.dep_3.name]
  weight      = 12364
}
