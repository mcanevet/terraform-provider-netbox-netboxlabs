resource "netbox_site" "dep_1" {
  name = "zzconformance9800"
  slug = "zzconformance9801"
}

resource "netbox_rack" "dep_2" {
  name    = "zzconformance9798"
  site_id = netbox_site.dep_1.id
}

resource "netbox_user" "dep_3" {
  password_wo = "Zzconformance9805"
  username    = "zzconformance9804"
}

resource "netbox_rack_reservation" "subject" {
  description = "zzconformance9806"
  rack_id     = netbox_rack.dep_2.id
  units       = [1]
  user_id     = netbox_user.dep_3.id
}
