resource "netbox_owner_group" "dep_1" {
  name = "zzconformance9369"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance9367"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance9372"
  slug = "zzconformance9373"
}

resource "netbox_manufacturer" "subject" {
  comments    = "zzconformance9370"
  description = "zzconformance9365"
  name        = "zzconformance9363"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance9364"
  tags        = [netbox_tag.dep_3.name]
}
