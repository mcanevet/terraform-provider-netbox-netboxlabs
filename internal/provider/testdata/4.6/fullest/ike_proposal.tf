resource "netbox_owner_group" "dep_1" {
  name = "zzconformance4075"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance4073"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance4078"
  slug = "zzconformance4079"
}

resource "netbox_ike_proposal" "subject" {
  authentication_algorithm = "hmac-sha1"
  authentication_method    = "preshared-keys"
  comments                 = "zzconformance4076"
  description              = "zzconformance4066"
  encryption_algorithm     = "aes-128-cbc"
  group                    = 1
  name                     = "zzconformance4065"
  owner_id                 = netbox_owner.dep_2.id
  sa_lifetime              = 4071
  tags                     = [netbox_tag.dep_3.name]
}
