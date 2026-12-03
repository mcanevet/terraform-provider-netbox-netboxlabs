resource "netbox_owner_group" "dep_1" {
  name = "zzconformance5085"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance5083"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance5088"
  slug = "zzconformance5089"
}

resource "netbox_ike_proposal" "subject" {
  authentication_algorithm = "hmac-sha1"
  authentication_method    = "preshared-keys"
  comments                 = "zzconformance5086"
  description              = "zzconformance5076"
  encryption_algorithm     = "aes-128-cbc"
  group                    = 1
  name                     = "zzconformance5075"
  owner_id                 = netbox_owner.dep_2.id
  sa_lifetime              = 5081
  tags                     = [netbox_tag.dep_3.name]
}
