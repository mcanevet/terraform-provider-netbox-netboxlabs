resource "netbox_ike_proposal" "dep_1" {
  authentication_method = "preshared-keys"
  encryption_algorithm  = "aes-128-cbc"
  group                 = 1
  name                  = "zzconformance5023"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance5031"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance5029"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance5034"
  slug = "zzconformance5035"
}

resource "netbox_ike_policy" "subject" {
  comments      = "zzconformance5032"
  description   = "zzconformance5020"
  name          = "zzconformance5019"
  owner_id      = netbox_owner.dep_3.id
  preshared_key = "zzconformance5027"
  proposal_ids  = [netbox_ike_proposal.dep_1.id]
  tags          = [netbox_tag.dep_4.name]
  version       = 2
}
