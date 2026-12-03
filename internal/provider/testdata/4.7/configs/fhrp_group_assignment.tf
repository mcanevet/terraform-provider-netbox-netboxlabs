resource "netbox_fhrp_group" "dep_1" {
  group_id = 4622
  protocol = "vrrp2"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance4626"
  slug = "zzconformance4627"
}

resource "netbox_fhrp_group_assignment" "subject" {
  group_id       = netbox_fhrp_group.dep_1.id
  interface_id   = netbox_site.dep_2.id
  interface_type = "dcim.site"
  priority       = 0
}
