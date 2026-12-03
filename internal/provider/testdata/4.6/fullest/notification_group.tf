resource "netbox_group" "dep_1" {
  name = "zzconformance8107"
}

resource "netbox_user" "dep_2" {
  password_wo = "Zzconformance8110"
  username    = "zzconformance8109"
}

resource "netbox_notification_group" "subject" {
  description = "zzconformance8105"
  group_ids   = [netbox_group.dep_1.id]
  name        = "zzconformance8104"
  user_ids    = [netbox_user.dep_2.id]
}
