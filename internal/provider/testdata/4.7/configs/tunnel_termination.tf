resource "netbox_tunnel" "dep_1" {
  encapsulation = "ipsec-transport"
  name          = "zzconformance13177"
  status        = "planned"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance13182"
  slug = "zzconformance13183"
}

resource "netbox_tunnel_termination" "subject" {
  role             = "peer"
  termination_id   = netbox_site.dep_2.id
  termination_type = "dcim.site"
  tunnel_id        = netbox_tunnel.dep_1.id
}
