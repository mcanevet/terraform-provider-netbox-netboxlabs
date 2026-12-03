resource "netbox_fhrp_group" "dep_1" {
  group_id = 3612
  protocol = "vrrp2"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance3616"
  slug = "zzconformance3617"
}

resource "netbox_fhrp_group_assignment" "subject" {
  group_id       = netbox_fhrp_group.dep_1.id
  interface_id   = netbox_site.dep_2.id
  interface_type = "dcim.site"
  priority       = 0
}
