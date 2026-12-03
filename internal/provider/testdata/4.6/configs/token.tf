resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance11009"
  username    = "zzconformance11008"
}

resource "netbox_token" "subject" {
  user_id = netbox_user.dep_1.id
}
