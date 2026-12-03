resource "netbox_site" "dep_1" {
  name = "zzconformance10820"
  slug = "zzconformance10821"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance10826"
  slug = "zzconformance10827"
}

resource "netbox_location" "dep_3" {
  name    = "zzconformance10823"
  site_id = netbox_site.dep_2.id
  slug    = "zzconformance10824"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance10833"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance10831"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance10836"
  slug = "zzconformance10837"
}

resource "netbox_power_panel" "subject" {
  comments    = "zzconformance10834"
  description = "zzconformance10829"
  location_id = netbox_location.dep_3.id
  name        = "zzconformance10828"
  owner_id    = netbox_owner.dep_5.id
  site_id     = netbox_site.dep_2.id
  tags        = [netbox_tag.dep_6.name]
}
