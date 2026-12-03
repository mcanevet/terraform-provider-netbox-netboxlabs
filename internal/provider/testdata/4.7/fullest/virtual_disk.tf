resource "netbox_site" "dep_1" {
  name = "zzconformance14360"
  slug = "zzconformance14361"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "zzconformance14358"
  site_id = netbox_site.dep_1.id
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance14368"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance14366"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance14370"
  slug = "zzconformance14371"
}

resource "netbox_virtual_disk" "subject" {
  description        = "zzconformance14363"
  name               = "zzconformance14362"
  owner_id           = netbox_owner.dep_4.id
  size               = 14364
  tags               = [netbox_tag.dep_5.name]
  virtual_machine_id = netbox_virtual_machine.dep_2.id
}
