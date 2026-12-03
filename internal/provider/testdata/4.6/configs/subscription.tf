resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance10770"
  username    = "zzconformance10769"
}

resource "netbox_rir" "dep_2" {
  name = "zzconformance10773"
  slug = "zzconformance10774"
}

resource "netbox_asn" "dep_3" {
  asn    = 10771
  rir_id = netbox_rir.dep_2.id
}

resource "netbox_subscription" "subject" {
  object_id   = netbox_asn.dep_3.id
  object_type = "ipam.asn"
  user_id     = netbox_user.dep_1.id
}
