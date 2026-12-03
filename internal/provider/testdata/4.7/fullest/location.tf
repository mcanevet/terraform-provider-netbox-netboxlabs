resource "netbox_site" "dep_1" {
  name = "zzconformance9230"
  slug = "zzconformance9231"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance9236"
  slug = "zzconformance9237"
}

resource "netbox_location" "dep_3" {
  name    = "zzconformance9233"
  site_id = netbox_site.dep_2.id
  slug    = "zzconformance9234"
}

resource "netbox_tenant" "dep_4" {
  name = "zzconformance9240"
  slug = "zzconformance9241"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance9245"
  slug = "zzconformance9246"
}

resource "netbox_owner_group" "dep_6" {
  name = "zzconformance9250"
}

resource "netbox_owner" "dep_7" {
  group_id = netbox_owner_group.dep_6.id
  name     = "zzconformance9248"
}

resource "netbox_location" "subject" {
  comments    = "zzconformance9251"
  description = "zzconformance9243"
  facility    = "zzconformance9242"
  name        = "zzconformance9227"
  owner_id    = netbox_owner.dep_7.id
  parent_id   = netbox_location.dep_3.id
  site_id     = netbox_site.dep_2.id
  slug        = "zzconformance9228"
  status      = "planned"
  tags        = [netbox_tag.dep_5.name]
  tenant_id   = netbox_tenant.dep_4.id
}
