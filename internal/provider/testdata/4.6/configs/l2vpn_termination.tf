resource "netbox_l2vpn" "dep_1" {
  name = "zzconformance7230"
  slug = "zzconformance7231"
  type = "vpws"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance7235"
  slug = "zzconformance7236"
}

resource "netbox_l2vpn_termination" "subject" {
  assigned_object_id   = netbox_site.dep_2.id
  assigned_object_type = "dcim.site"
  l2vpn_id             = netbox_l2vpn.dep_1.id
}
