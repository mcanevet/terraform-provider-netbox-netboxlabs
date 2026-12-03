resource "netbox_site" "dep_1" {
  name = "zzconformance8818"
  slug = "zzconformance8819"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance8824"
  slug = "zzconformance8825"
}

resource "netbox_location" "dep_3" {
  name    = "zzconformance8821"
  site_id = netbox_site.dep_2.id
  slug    = "zzconformance8822"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance8831"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance8829"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance8834"
  slug = "zzconformance8835"
}

resource "netbox_power_panel" "subject" {
  comments    = "zzconformance8832"
  description = "zzconformance8827"
  location_id = netbox_location.dep_3.id
  name        = "zzconformance8826"
  owner_id    = netbox_owner.dep_5.id
  site_id     = netbox_site.dep_2.id
  tags        = [netbox_tag.dep_6.name]
}
