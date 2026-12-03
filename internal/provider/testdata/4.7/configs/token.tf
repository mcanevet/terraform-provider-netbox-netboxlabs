resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance13005"
  username    = "zzconformance13004"
}

resource "netbox_token" "subject" {
  user_id = netbox_user.dep_1.id
}
