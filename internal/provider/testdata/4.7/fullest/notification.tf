resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance10090"
  username    = "zzconformance10089"
}

resource "netbox_rir" "dep_2" {
  name = "zzconformance10095"
  slug = "zzconformance10096"
}

resource "netbox_asn" "dep_3" {
  asn    = 10093
  rir_id = netbox_rir.dep_2.id
}

resource "netbox_notification" "subject" {
  event_type  = "object_created"
  object_id   = netbox_asn.dep_3.id
  object_type = "ipam.asn"
  read        = "2020-01-01T00:00:00Z"
  user_id     = netbox_user.dep_1.id
}
