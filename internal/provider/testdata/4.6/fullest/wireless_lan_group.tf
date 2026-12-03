resource "netbox_wireless_lan_group" "dep_1" {
  name = "zzconformance12969"
  slug = "zzconformance12970"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance12973"
  slug = "zzconformance12974"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance12978"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance12976"
}

resource "netbox_wireless_lan_group" "subject" {
  comments    = "zzconformance12979"
  description = "zzconformance12971"
  name        = "zzconformance12966"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_wireless_lan_group.dep_1.id
  slug        = "zzconformance12967"
  tags        = [netbox_tag.dep_2.name]
}
