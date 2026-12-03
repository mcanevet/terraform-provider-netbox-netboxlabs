resource "netbox_vrf" "dep_1" {
  name = "zzconformance5217"
}

resource "netbox_tenant" "dep_2" {
  name = "zzconformance5219"
  slug = "zzconformance5220"
}

resource "netbox_role" "dep_3" {
  name = "zzconformance5223"
  slug = "zzconformance5224"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance5229"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance5227"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance5232"
  slug = "zzconformance5233"
}

resource "netbox_ip_range" "subject" {
  comments       = "zzconformance5230"
  description    = "zzconformance5225"
  end_address    = "10.20.95.1/24"
  mark_populated = false
  mark_utilized  = false
  owner_id       = netbox_owner.dep_5.id
  role_id        = netbox_role.dep_3.id
  start_address  = "10.20.94.1/24"
  status         = "active"
  tags           = [netbox_tag.dep_6.name]
  tenant_id      = netbox_tenant.dep_2.id
  vrf_id         = netbox_vrf.dep_1.id
}
