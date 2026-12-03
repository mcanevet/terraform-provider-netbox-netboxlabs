resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance12766"
  username    = "zzconformance12765"
}

resource "netbox_rir" "dep_2" {
  name = "zzconformance12769"
  slug = "zzconformance12770"
}

resource "netbox_asn" "dep_3" {
  asn    = 12767
  rir_id = netbox_rir.dep_2.id
}

resource "netbox_subscription" "subject" {
  object_id   = netbox_asn.dep_3.id
  object_type = "ipam.asn"
  user_id     = netbox_user.dep_1.id
}
