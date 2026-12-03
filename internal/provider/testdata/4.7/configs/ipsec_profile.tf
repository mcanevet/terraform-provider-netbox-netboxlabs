resource "netbox_ike_policy" "dep_1" {
  name    = "zzconformance5324"
  version = 2
}

resource "netbox_ipsec_policy" "dep_2" {
  name = "zzconformance5327"
}

resource "netbox_ipsec_profile" "subject" {
  ike_policy_id   = netbox_ike_policy.dep_1.id
  ipsec_policy_id = netbox_ipsec_policy.dep_2.id
  mode            = "esp"
  name            = "zzconformance5321"
}
