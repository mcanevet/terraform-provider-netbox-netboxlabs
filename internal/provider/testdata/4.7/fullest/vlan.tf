resource "netbox_site" "dep_1" {
  name = "zzconformance13316"
  slug = "zzconformance13317"
}

resource "netbox_vlan_group" "dep_2" {
  name = "zzconformance13319"
  slug = "zzconformance13320"
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance13324"
  slug = "zzconformance13325"
}

resource "netbox_role" "dep_4" {
  name = "zzconformance13328"
  slug = "zzconformance13329"
}

resource "netbox_owner_group" "dep_5" {
  name = "zzconformance13335"
}

resource "netbox_owner" "dep_6" {
  group_id = netbox_owner_group.dep_5.id
  name     = "zzconformance13333"
}

resource "netbox_tag" "dep_7" {
  name = "zzconformance13338"
  slug = "zzconformance13339"
}

resource "netbox_vlan" "subject" {
  comments    = "zzconformance13336"
  description = "zzconformance13330"
  group_id    = netbox_vlan_group.dep_2.id
  name        = "zzconformance13322"
  owner_id    = netbox_owner.dep_6.id
  qinq_role   = "svlan"
  role_id     = netbox_role.dep_4.id
  site_id     = netbox_site.dep_1.id
  status      = "active"
  tags        = [netbox_tag.dep_7.name]
  tenant_id   = netbox_tenant.dep_3.id
  vid         = 1
}
