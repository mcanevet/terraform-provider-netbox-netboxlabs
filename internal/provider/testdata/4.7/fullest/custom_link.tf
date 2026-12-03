resource "netbox_owner_group" "dep_1" {
  name = "zzconformance3459"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance3457"
}

resource "netbox_custom_link" "subject" {
  button_class = "default"
  enabled      = false
  group_name   = "zzconformance3453"
  link_text    = "zzconformance3450"
  link_url     = "zzconformance3451"
  name         = "zzconformance3448"
  new_window   = false
  object_types = []
  owner_id     = netbox_owner.dep_2.id
  weight       = 3452
}
