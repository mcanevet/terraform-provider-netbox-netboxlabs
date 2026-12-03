resource "netbox_tunnel_group" "dep_1" {
  name = "zzconformance11083"
  slug = "zzconformance11084"
}

resource "netbox_ike_policy" "dep_2" {
  name    = "zzconformance11090"
  version = 2
}

resource "netbox_ipsec_policy" "dep_3" {
  name = "zzconformance11093"
}

resource "netbox_ipsec_profile" "dep_4" {
  ike_policy_id   = netbox_ike_policy.dep_2.id
  ipsec_policy_id = netbox_ipsec_policy.dep_3.id
  mode            = "esp"
  name            = "zzconformance11087"
}

resource "netbox_tenant" "dep_5" {
  name = "zzconformance11095"
  slug = "zzconformance11096"
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance11102"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance11100"
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance11105"
  slug = "zzconformance11106"
}

resource "netbox_tunnel" "subject" {
  comments         = "zzconformance11103"
  description      = "zzconformance11098"
  encapsulation    = "ipsec-transport"
  group_id         = netbox_tunnel_group.dep_1.id
  ipsec_profile_id = netbox_ipsec_profile.dep_4.id
  name             = "zzconformance11080"
  owner_id         = netbox_owner.dep_7.id
  status           = "planned"
  tags             = [netbox_tag.dep_8.name]
  tenant_id        = netbox_tenant.dep_5.id
  tunnel_id        = 11097
}
