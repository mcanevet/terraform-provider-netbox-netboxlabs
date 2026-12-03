resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance8078"
  username    = "zzconformance8077"
}

resource "netbox_rir" "dep_2" {
  name = "zzconformance8082"
  slug = "zzconformance8083"
}

resource "netbox_asn" "dep_3" {
  asn    = 8080
  rir_id = netbox_rir.dep_2.id
}

resource "netbox_notification" "subject" {
  event_type  = "object_created"
  object_id   = netbox_asn.dep_3.id
  object_type = "ipam.asn"
  user_id     = netbox_user.dep_1.id
}
