resource "netbox_ipsec_proposal" "dep_1" {
  encryption_algorithm = "aes-128-cbc"
  name                 = "zzconformance5270"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance5276"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance5274"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance5279"
  slug = "zzconformance5280"
}

resource "netbox_ipsec_policy" "subject" {
  comments     = "zzconformance5277"
  description  = "zzconformance5268"
  name         = "zzconformance5267"
  owner_id     = netbox_owner.dep_3.id
  pfs_group    = 1
  proposal_ids = [netbox_ipsec_proposal.dep_1.id]
  tags         = [netbox_tag.dep_4.name]
}
