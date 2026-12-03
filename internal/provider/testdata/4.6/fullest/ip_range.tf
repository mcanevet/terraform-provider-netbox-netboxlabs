resource "netbox_vrf" "dep_1" {
  name = "zzconformance4207"
}

resource "netbox_tenant" "dep_2" {
  name = "zzconformance4209"
  slug = "zzconformance4210"
}

resource "netbox_role" "dep_3" {
  name = "zzconformance4213"
  slug = "zzconformance4214"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance4219"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance4217"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance4222"
  slug = "zzconformance4223"
}

resource "netbox_ip_range" "subject" {
  comments       = "zzconformance4220"
  description    = "zzconformance4215"
  end_address    = "10.16.109.1/24"
  mark_populated = false
  mark_utilized  = false
  owner_id       = netbox_owner.dep_5.id
  role_id        = netbox_role.dep_3.id
  start_address  = "10.16.108.1/24"
  status         = "active"
  tags           = [netbox_tag.dep_6.name]
  tenant_id      = netbox_tenant.dep_2.id
  vrf_id         = netbox_vrf.dep_1.id
}
