resource "netbox_group" "dep_1" {
  name = "zzconformance10109"
}

resource "netbox_user" "dep_2" {
  password_wo = "Zzconformance10112"
  username    = "zzconformance10111"
}

resource "netbox_notification_group" "subject" {
  description = "zzconformance10107"
  group_ids   = [netbox_group.dep_1.id]
  name        = "zzconformance10106"
  user_ids    = [netbox_user.dep_2.id]
}
