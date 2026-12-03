resource "netbox_site" "dep_1" {
  name = "example-11810"
  slug = "example-11811"
}

resource "netbox_rack" "dep_2" {
  name    = "example-11808"
  site_id = netbox_site.dep_1.id
}

resource "netbox_user" "dep_3" {
  password_wo = "Example-11815"
  username    = "example-11814"
}

resource "netbox_rack_reservation" "example" {
  description = "example-11816"
  rack_id     = netbox_rack.dep_2.id
  units       = [1]
  user_id     = netbox_user.dep_3.id
}
