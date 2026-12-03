resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance8088"
  username    = "zzconformance8087"
}

resource "netbox_rir" "dep_2" {
  name = "zzconformance8093"
  slug = "zzconformance8094"
}

resource "netbox_asn" "dep_3" {
  asn    = 8091
  rir_id = netbox_rir.dep_2.id
}

resource "netbox_notification" "subject" {
  event_type  = "object_created"
  object_id   = netbox_asn.dep_3.id
  object_type = "ipam.asn"
  read        = "2020-01-01T00:00:00Z"
  user_id     = netbox_user.dep_1.id
}
