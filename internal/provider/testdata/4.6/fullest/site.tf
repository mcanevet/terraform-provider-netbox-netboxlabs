resource "netbox_region" "dep_1" {
  name = "zzconformance10673"
  slug = "zzconformance10674"
}

resource "netbox_site_group" "dep_2" {
  name = "zzconformance10676"
  slug = "zzconformance10677"
}

resource "netbox_tenant" "dep_3" {
  name = "zzconformance10679"
  slug = "zzconformance10680"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance10691"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance10689"
}

resource "netbox_rir" "dep_6" {
  name = "zzconformance10696"
  slug = "zzconformance10697"
}

resource "netbox_asn" "dep_7" {
  asn    = 10694
  rir_id = netbox_rir.dep_6.id
}

resource "netbox_tag" "dep_8" {
  name = "zzconformance10699"
  slug = "zzconformance10700"
}

resource "netbox_site" "subject" {
  asn_ids          = [netbox_asn.dep_7.id]
  comments         = "zzconformance10692"
  description      = "zzconformance10683"
  facility         = "zzconformance10681"
  group_id         = netbox_site_group.dep_2.id
  latitude         = 1.0
  longitude        = 1.0
  name             = "zzconformance10669"
  owner_id         = netbox_owner.dep_5.id
  physical_address = "zzconformance10684"
  region_id        = netbox_region.dep_1.id
  shipping_address = "zzconformance10685"
  slug             = "zzconformance10670"
  status           = "planned"
  tags             = [netbox_tag.dep_8.name]
  tenant_id        = netbox_tenant.dep_3.id
  time_zone        = "Africa/Abidjan"
}
