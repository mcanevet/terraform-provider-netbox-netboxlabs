resource "netbox_tunnel" "dep_1" {
  encapsulation = "ipsec-transport"
  name          = "zzconformance11181"
  status        = "planned"
}

resource "netbox_site" "dep_2" {
  name = "zzconformance11186"
  slug = "zzconformance11187"
}

resource "netbox_tunnel_termination" "subject" {
  role             = "peer"
  termination_id   = netbox_site.dep_2.id
  termination_type = "dcim.site"
  tunnel_id        = netbox_tunnel.dep_1.id
}
