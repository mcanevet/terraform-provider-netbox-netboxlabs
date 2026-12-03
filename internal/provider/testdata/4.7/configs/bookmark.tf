resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance0221"
  username    = "zzconformance0220"
}

resource "netbox_rir" "dep_2" {
  name = "zzconformance0224"
  slug = "zzconformance0225"
}

resource "netbox_asn" "dep_3" {
  asn    = 222
  rir_id = netbox_rir.dep_2.id
}

resource "netbox_bookmark" "subject" {
  object_id   = netbox_asn.dep_3.id
  object_type = "ipam.asn"
  user_id     = netbox_user.dep_1.id
}
