resource "netbox_tunnel" "dep_1" {
  encapsulation = "ipsec-transport"
  name          = "zzconformance11189"
  status        = "planned"
}

resource "netbox_ip_address" "dep_2" {
  address = "10.43.187.1/24"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance11197"
  slug = "zzconformance11198"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance11199"
  slug = "zzconformance11200"
}

resource "netbox_tunnel_termination" "subject" {
  outside_ip_id    = netbox_ip_address.dep_2.id
  role             = "peer"
  tags             = [netbox_tag.dep_3.name]
  termination_id   = netbox_site.dep_4.id
  termination_type = "dcim.site"
  tunnel_id        = netbox_tunnel.dep_1.id
}
