resource "netbox_tunnel_group" "dep_1" {
  name = "zzconformance13079"
  slug = "zzconformance13080"
}

resource "netbox_ike_policy" "dep_2" {
  name    = "zzconformance13086"
  version = 2
}

resource "netbox_ipsec_policy" "dep_3" {
  name = "zzconformance13089"
}

resource "netbox_ipsec_profile" "dep_4" {
  ike_policy_id   = netbox_ike_policy.dep_2.id
  ipsec_policy_id = netbox_ipsec_policy.dep_3.id
  mode            = "esp"
  name            = "zzconformance13083"
}

resource "netbox_tenant" "dep_5" {
  name = "zzconformance13091"
  slug = "zzconformance13092"
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance13098"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance13096"
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance13101"
  slug = "zzconformance13102"
}

resource "netbox_tunnel" "subject" {
  comments         = "zzconformance13099"
  description      = "zzconformance13094"
  encapsulation    = "ipsec-transport"
  group_id         = netbox_tunnel_group.dep_1.id
  ipsec_profile_id = netbox_ipsec_profile.dep_4.id
  name             = "zzconformance13076"
  owner_id         = netbox_owner.dep_7.id
  status           = "planned"
  tags             = [netbox_tag.dep_8.name]
  tenant_id        = netbox_tenant.dep_5.id
  tunnel_id        = 13093
}
