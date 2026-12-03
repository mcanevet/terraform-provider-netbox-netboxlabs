resource "netbox_owner_group" "dep_1" {
  name = "zzconformance8146"
}

resource "netbox_group" "dep_2" {
  name = "zzconformance8149"
}

resource "netbox_user" "dep_3" {
  password_wo = "Zzconformance8152"
  username    = "zzconformance8151"
}

resource "netbox_owner" "subject" {
  description    = "zzconformance8147"
  group_id       = netbox_owner_group.dep_1.id
  name           = "zzconformance8144"
  user_group_ids = [netbox_group.dep_2.id]
  user_ids       = [netbox_user.dep_3.id]
}
