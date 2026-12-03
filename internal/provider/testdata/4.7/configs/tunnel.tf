resource "netbox_tunnel" "subject" {
  encapsulation = "ipsec-transport"
  name          = "zzconformance13073"
  status        = "planned"
}
