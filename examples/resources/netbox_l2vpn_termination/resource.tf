resource "netbox_l2vpn" "dep_1" {
  name = "example-9148"
  slug = "example-9149"
  type = "vpws"
}

resource "netbox_site" "dep_2" {
  name = "example-9153"
  slug = "example-9154"
}

resource "netbox_l2vpn_termination" "example" {
  assigned_object_id   = netbox_site.dep_2.id
  assigned_object_type = "dcim.site"
  l2vpn_id             = netbox_l2vpn.dep_1.id
}
