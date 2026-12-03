resource "netbox_owner_group" "dep_1" {
  name = "zzconformance10148"
}

resource "netbox_group" "dep_2" {
  name = "zzconformance10151"
}

resource "netbox_user" "dep_3" {
  password_wo = "Zzconformance10154"
  username    = "zzconformance10153"
}

resource "netbox_owner" "subject" {
  description    = "zzconformance10149"
  group_id       = netbox_owner_group.dep_1.id
  name           = "zzconformance10146"
  user_group_ids = [netbox_group.dep_2.id]
  user_ids       = [netbox_user.dep_3.id]
}
