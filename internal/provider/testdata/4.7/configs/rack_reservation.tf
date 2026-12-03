resource "netbox_site" "dep_1" {
  name = "zzconformance11810"
  slug = "zzconformance11811"
}

resource "netbox_rack" "dep_2" {
  name    = "zzconformance11808"
  site_id = netbox_site.dep_1.id
}

resource "netbox_user" "dep_3" {
  password_wo = "Zzconformance11815"
  username    = "zzconformance11814"
}

resource "netbox_rack_reservation" "subject" {
  description = "zzconformance11816"
  rack_id     = netbox_rack.dep_2.id
  units       = [1]
  user_id     = netbox_user.dep_3.id
}
