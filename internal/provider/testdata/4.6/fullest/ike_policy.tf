resource "netbox_ike_proposal" "dep_1" {
  authentication_method = "preshared-keys"
  encryption_algorithm  = "aes-128-cbc"
  group                 = 1
  name                  = "zzconformance4013"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance4021"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance4019"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance4024"
  slug = "zzconformance4025"
}

resource "netbox_ike_policy" "subject" {
  comments      = "zzconformance4022"
  description   = "zzconformance4010"
  name          = "zzconformance4009"
  owner_id      = netbox_owner.dep_3.id
  preshared_key = "zzconformance4017"
  proposal_ids  = [netbox_ike_proposal.dep_1.id]
  tags          = [netbox_tag.dep_4.name]
  version       = 2
}
