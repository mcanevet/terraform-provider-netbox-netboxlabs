resource "netbox_site" "dep_1" {
  name = "zzconformance7312"
  slug = "zzconformance7313"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance7318"
  slug = "zzconformance7319"
}

resource "netbox_location" "dep_3" {
  name    = "zzconformance7315"
  site_id = netbox_site.dep_2.id
  slug    = "zzconformance7316"
}

resource "netbox_tenant" "dep_4" {
  name = "zzconformance7322"
  slug = "zzconformance7323"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance7327"
  slug = "zzconformance7328"
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance7332"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance7330"
}

resource "netbox_location" "subject" {
  comments    = "zzconformance7333"
  description = "zzconformance7325"
  facility    = "zzconformance7324"
  name        = "zzconformance7309"
  owner_id    = netbox_owner.dep_7.id
  parent_id   = netbox_location.dep_3.id
  site_id     = netbox_site.dep_2.id
  slug        = "zzconformance7310"
  status      = "planned"
  tags        = [netbox_tag.dep_5.name]
  tenant_id   = netbox_tenant.dep_4.id
}
