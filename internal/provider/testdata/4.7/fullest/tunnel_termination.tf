resource "netbox_tunnel" "dep_1" {
  encapsulation = "ipsec-transport"
  name          = "zzconformance13185"
  status        = "planned"
}

resource "netbox_ip_address" "dep_2" {
  address = "10.51.135.1/24"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance13193"
  slug = "zzconformance13194"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance13195"
  slug = "zzconformance13196"
}

resource "netbox_tunnel_termination" "subject" {
  outside_ip_id    = netbox_ip_address.dep_2.id
  role             = "peer"
  tags             = [netbox_tag.dep_3.name]
  termination_id   = netbox_site.dep_4.id
  termination_type = "dcim.site"
  tunnel_id        = netbox_tunnel.dep_1.id
}
