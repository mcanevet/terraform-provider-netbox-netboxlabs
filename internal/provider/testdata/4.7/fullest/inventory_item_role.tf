resource "netbox_owner_group" "dep_1" {
  name = "zzconformance8914"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance8912"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance8917"
  slug = "zzconformance8918"
}

resource "netbox_inventory_item_role" "subject" {
  color       = "0022cd"
  comments    = "zzconformance8915"
  description = "zzconformance8910"
  name        = "zzconformance8907"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance8908"
  tags        = [netbox_tag.dep_3.name]
}
