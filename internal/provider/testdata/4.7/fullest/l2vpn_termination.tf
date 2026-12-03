resource "netbox_l2vpn" "dep_1" {
  name = "zzconformance9156"
  slug = "zzconformance9157"
  type = "vpws"
}

resource "netbox_tag" "dep_2" {
  name = "zzconformance9162"
  slug = "zzconformance9163"
}

resource "netbox_site" "dep_3" {
  name = "zzconformance9164"
  slug = "zzconformance9165"
}

resource "netbox_l2vpn_termination" "subject" {
  assigned_object_id   = netbox_site.dep_3.id
  assigned_object_type = "dcim.site"
  l2vpn_id             = netbox_l2vpn.dep_1.id
  tags                 = [netbox_tag.dep_2.name]
}
