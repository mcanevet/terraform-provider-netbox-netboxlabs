resource "netbox_owner_group" "dep_1" {
  name = "zzconformance6996"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance6994"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance6999"
  slug = "zzconformance7000"
}

resource "netbox_inventory_item_role" "subject" {
  color       = "001b4f"
  comments    = "zzconformance6997"
  description = "zzconformance6992"
  name        = "zzconformance6989"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance6990"
  tags        = [netbox_tag.dep_3.name]
}
