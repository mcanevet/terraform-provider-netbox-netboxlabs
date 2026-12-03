resource "netbox_owner_group" "dep_1" {
  name = "zzconformance9492"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance9490"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance9495"
  slug = "zzconformance9496"
}

resource "netbox_rir" "subject" {
  comments    = "zzconformance9493"
  description = "zzconformance9488"
  is_private  = false
  name        = "zzconformance9485"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance9486"
  tags        = [netbox_tag.dep_3.name]
}
