resource "netbox_owner_group" "dep_1" {
  name = "zzconformance13136"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance13134"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance13139"
  slug = "zzconformance13140"
}

resource "netbox_tunnel_group" "subject" {
  comments    = "zzconformance13137"
  description = "zzconformance13132"
  name        = "zzconformance13130"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance13131"
  tags        = [netbox_tag.dep_3.name]
}
