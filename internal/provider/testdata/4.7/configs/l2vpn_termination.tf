resource "netbox_l2vpn" "dep_1" {
  name = "zzconformance9148"
  slug = "zzconformance9149"
  type = "vpws"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance9153"
  slug = "zzconformance9154"
}

resource "netbox_l2vpn_termination" "subject" {
  assigned_object_id   = netbox_site.dep_2.id
  assigned_object_type = "dcim.site"
  l2vpn_id             = netbox_l2vpn.dep_1.id
}
