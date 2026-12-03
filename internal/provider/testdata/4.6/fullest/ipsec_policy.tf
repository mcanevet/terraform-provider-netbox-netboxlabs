resource "netbox_ipsec_proposal" "dep_1" {
  encryption_algorithm = "aes-128-cbc"
  name                 = "zzconformance4260"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance4266"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance4264"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance4269"
  slug = "zzconformance4270"
}

resource "netbox_ipsec_policy" "subject" {
  comments     = "zzconformance4267"
  description  = "zzconformance4258"
  name         = "zzconformance4257"
  owner_id     = netbox_owner.dep_3.id
  pfs_group    = 1
  proposal_ids = [netbox_ipsec_proposal.dep_1.id]
  tags         = [netbox_tag.dep_4.name]
}
