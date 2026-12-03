resource "netbox_l2vpn" "dep_1" {
  name = "zzconformance7238"
  slug = "zzconformance7239"
  type = "vpws"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance7244"
  slug = "zzconformance7245"
}

resource "netbox_site" "dep_3" {
  name = "zzconformance7246"
  slug = "zzconformance7247"
}

resource "netbox_l2vpn_termination" "subject" {
  assigned_object_id   = netbox_site.dep_3.id
  assigned_object_type = "dcim.site"
  l2vpn_id             = netbox_l2vpn.dep_1.id
  tags                 = [netbox_tag.dep_2.name]
}
