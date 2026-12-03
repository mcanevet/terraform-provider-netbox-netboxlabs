resource "netbox_site" "dep_1" {
  name = "zzconformance11820"
  slug = "zzconformance11821"
}

resource "netbox_rack" "dep_2" {
  name    = "zzconformance11818"
  site_id = netbox_site.dep_1.id
}

resource "netbox_user" "dep_3" {
  password_wo = "Zzconformance11826"
  username    = "zzconformance11825"
}

resource "netbox_tenant" "dep_4" {
  name = "zzconformance11828"
  slug = "zzconformance11829"
}

resource "netbox_owner_group" "dep_5" {
  name = "zzconformance11834"
}

resource "netbox_owner" "dep_6" {
  group_id = netbox_owner_group.dep_5.id
  name     = "zzconformance11832"
}

resource "netbox_tag" "dep_7" {
  name = "zzconformance11837"
  slug = "zzconformance11838"
}

resource "netbox_rack_reservation" "subject" {
  comments    = "zzconformance11835"
  description = "zzconformance11830"
  owner_id    = netbox_owner.dep_6.id
  rack_id     = netbox_rack.dep_2.id
  status      = "pending"
  tags        = [netbox_tag.dep_7.name]
  tenant_id   = netbox_tenant.dep_4.id
  units       = [1]
  user_id     = netbox_user.dep_3.id
}
