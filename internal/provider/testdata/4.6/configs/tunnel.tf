resource "netbox_tunnel" "subject" {
  encapsulation = "ipsec-transport"
  name          = "zzconformance11077"
  status        = "planned"
}
