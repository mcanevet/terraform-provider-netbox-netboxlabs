resource "netbox_tunnel" "example" {
  encapsulation = "ipsec-transport"
  name          = "example-13073"
  status        = "planned"
}
