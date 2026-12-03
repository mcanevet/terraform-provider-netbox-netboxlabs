resource "netbox_wireless_lan_group" "dep_1" {
  name = "zzconformance14918"
  slug = "zzconformance14919"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance14922"
  slug = "zzconformance14923"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance14927"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance14925"
}

resource "netbox_wireless_lan_group" "subject" {
  comments    = "zzconformance14928"
  description = "zzconformance14920"
  name        = "zzconformance14915"
  owner_id    = netbox_owner.dep_4.id
  parent_id   = netbox_wireless_lan_group.dep_1.id
  slug        = "zzconformance14916"
  tags        = [netbox_tag.dep_2.name]
}
