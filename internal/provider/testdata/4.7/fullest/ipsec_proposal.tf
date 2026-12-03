resource "netbox_owner_group" "dep_1" {
  name = "zzconformance5386"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance5384"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance5389"
  slug = "zzconformance5390"
}

resource "netbox_ipsec_proposal" "subject" {
  authentication_algorithm = "hmac-sha1"
  comments                 = "zzconformance5387"
  description              = "zzconformance5378"
  encryption_algorithm     = "aes-128-cbc"
  name                     = "zzconformance5377"
  owner_id                 = netbox_owner.dep_2.id
  sa_lifetime_data         = 5382
  sa_lifetime_seconds      = 5381
  tags                     = [netbox_tag.dep_3.name]
}
