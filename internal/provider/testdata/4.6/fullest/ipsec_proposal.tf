resource "netbox_owner_group" "dep_1" {
  name = "zzconformance4376"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance4374"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance4379"
  slug = "zzconformance4380"
}

resource "netbox_ipsec_proposal" "subject" {
  authentication_algorithm = "hmac-sha1"
  comments                 = "zzconformance4377"
  description              = "zzconformance4368"
  encryption_algorithm     = "aes-128-cbc"
  name                     = "zzconformance4367"
  owner_id                 = netbox_owner.dep_2.id
  sa_lifetime_data         = 4372
  sa_lifetime_seconds      = 4371
  tags                     = [netbox_tag.dep_3.name]
}
