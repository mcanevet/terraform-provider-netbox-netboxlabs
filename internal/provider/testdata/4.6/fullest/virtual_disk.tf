resource "netbox_site" "dep_1" {
  name = "zzconformance12332"
  slug = "zzconformance12333"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "zzconformance12330"
  site_id = netbox_site.dep_1.id
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance12340"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance12338"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance12342"
  slug = "zzconformance12343"
}

resource "netbox_virtual_disk" "subject" {
  description        = "zzconformance12335"
  name               = "zzconformance12334"
  owner_id           = netbox_owner.dep_4.id
  size               = 12336
  tags               = [netbox_tag.dep_5.name]
  virtual_machine_id = netbox_virtual_machine.dep_2.id
}
