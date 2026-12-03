resource "netbox_owner_group" "dep_1" {
  name = "zzconformance2454"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance2452"
}

resource "netbox_custom_link" "subject" {
  button_class = "default"
  enabled      = false
  group_name   = "zzconformance2448"
  link_text    = "zzconformance2445"
  link_url     = "zzconformance2446"
  name         = "zzconformance2443"
  new_window   = false
  object_types = []
  owner_id     = netbox_owner.dep_2.id
  weight       = 2447
}
