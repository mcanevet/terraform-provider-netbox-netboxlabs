resource "netbox_ike_policy" "dep_1" {
  name    = "zzconformance4322"
  version = 2
}

resource "netbox_ipsec_policy" "dep_2" {
  name = "zzconformance4325"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance4329"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance4327"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance4332"
  slug = "zzconformance4333"
}

resource "netbox_ipsec_profile" "subject" {
  comments        = "zzconformance4330"
  description     = "zzconformance4319"
  ike_policy_id   = netbox_ike_policy.dep_1.id
  ipsec_policy_id = netbox_ipsec_policy.dep_2.id
  mode            = "esp"
  name            = "zzconformance4318"
  owner_id        = netbox_owner.dep_4.id
  tags            = [netbox_tag.dep_5.name]
}
