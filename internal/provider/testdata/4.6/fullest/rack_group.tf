resource "netbox_owner_group" "dep_1" {
  name = "zzconformance9737"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance9735"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance9740"
  slug = "zzconformance9741"
}

resource "netbox_rack_group" "subject" {
  comments    = "zzconformance9738"
  description = "zzconformance9733"
  name        = "zzconformance9731"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance9732"
  tags        = [netbox_tag.dep_3.name]
}
