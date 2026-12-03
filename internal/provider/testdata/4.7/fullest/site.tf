resource "netbox_region" "dep_1" {
  name = "zzconformance12669"
  slug = "zzconformance12670"
}

resource "netbox_site_group" "dep_2" {
  name = "zzconformance12672"
  slug = "zzconformance12673"
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance12675"
  slug = "zzconformance12676"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance12687"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance12685"
}

resource "netbox_rir" "dep_6" {
  name = "zzconformance12692"
  slug = "zzconformance12693"
}

resource "netbox_asn" "dep_7" {
  asn    = 12690
  rir_id = netbox_rir.dep_6.id
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance12695"
  slug = "zzconformance12696"
}

resource "netbox_site" "subject" {
  asn_ids          = [netbox_asn.dep_7.id]
  comments         = "zzconformance12688"
  description      = "zzconformance12679"
  facility         = "zzconformance12677"
  group_id         = netbox_site_group.dep_2.id
  latitude         = 1.0
  longitude        = 1.0
  name             = "zzconformance12665"
  owner_id         = netbox_owner.dep_5.id
  physical_address = "zzconformance12680"
  region_id        = netbox_region.dep_1.id
  shipping_address = "zzconformance12681"
  slug             = "zzconformance12666"
  status           = "planned"
  tags             = [netbox_tag.dep_8.name]
  tenant_id        = netbox_tenant.dep_3.id
  time_zone        = "Africa/Abidjan"
}
