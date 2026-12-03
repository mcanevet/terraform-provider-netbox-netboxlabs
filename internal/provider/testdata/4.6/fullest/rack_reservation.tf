resource "netbox_site" "dep_1" {
  name = "zzconformance9810"
  slug = "zzconformance9811"
}

resource "netbox_rack" "dep_2" {
  name    = "zzconformance9808"
  site_id = netbox_site.dep_1.id
}

resource "netbox_user" "dep_3" {
  password_wo = "Zzconformance9816"
  username    = "zzconformance9815"
}

resource "netbox_tenant" "dep_4" {
  name = "zzconformance9818"
  slug = "zzconformance9819"
}

resource "netbox_owner_group" "dep_5" {
  name = "zzconformance9824"
}

resource "netbox_owner" "dep_6" {
  group_id = netbox_owner_group.dep_5.id
  name     = "zzconformance9822"
}

resource "netbox_tag" "dep_7" {
  name = "zzconformance9827"
  slug = "zzconformance9828"
}

resource "netbox_rack_reservation" "subject" {
  comments    = "zzconformance9825"
  description = "zzconformance9820"
  owner_id    = netbox_owner.dep_6.id
  rack_id     = netbox_rack.dep_2.id
  status      = "pending"
  tags        = [netbox_tag.dep_7.name]
  tenant_id   = netbox_tenant.dep_4.id
  units       = [1]
  user_id     = netbox_user.dep_3.id
}
