resource "netbox_ike_policy" "dep_1" {
  name    = "zzconformance5332"
  version = 2
}

resource "netbox_ipsec_policy" "dep_2" {
  name = "zzconformance5335"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance5339"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance5337"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance5342"
  slug = "zzconformance5343"
}

resource "netbox_ipsec_profile" "subject" {
  comments        = "zzconformance5340"
  description     = "zzconformance5329"
  ike_policy_id   = netbox_ike_policy.dep_1.id
  ipsec_policy_id = netbox_ipsec_policy.dep_2.id
  mode            = "esp"
  name            = "zzconformance5328"
  owner_id        = netbox_owner.dep_4.id
  tags            = [netbox_tag.dep_5.name]
}
