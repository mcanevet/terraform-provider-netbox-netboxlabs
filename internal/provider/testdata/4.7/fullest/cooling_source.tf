resource "netbox_site" "dep_1" {
  name = "zzconformance3102"
  slug = "zzconformance3103"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance3108"
  slug = "zzconformance3109"
}

resource "netbox_location" "dep_3" {
  name    = "zzconformance3105"
  site_id = netbox_site.dep_2.id
  slug    = "zzconformance3106"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance3119"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance3117"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance3122"
  slug = "zzconformance3123"
}

resource "netbox_cooling_source" "subject" {
  comments         = "zzconformance3120"
  cooling_capacity = 1.0
  description      = "zzconformance3115"
  fluid_type       = "water"
  location_id      = netbox_location.dep_3.id
  name             = "zzconformance3110"
  owner_id         = netbox_owner.dep_5.id
  site_id          = netbox_site.dep_2.id
  status           = "offline"
  tags             = [netbox_tag.dep_6.name]
  type             = "chiller"
}
